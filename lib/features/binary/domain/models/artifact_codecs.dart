import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:pointycastle/api.dart';
import 'package:pointycastle/block/aes.dart';
import 'package:pointycastle/block/modes/cbc.dart';
import 'package:pointycastle/block/modes/ecb.dart';
import 'package:pointycastle/padded_block_cipher/padded_block_cipher_impl.dart';
import 'package:pointycastle/paddings/pkcs7.dart';

import 'package:Aisupass/features/binary/domain/models/binary_info.dart';

/// 解码结果：用了哪种方案、解出来的字节、以及一句可核查的说明。
class DecodeOutcome {
  const DecodeOutcome({
    required this.scheme,
    required this.data,
    this.note = '',
    this.keyUsed = '',
  });

  final String scheme;
  final Uint8List data;
  final String note;
  final String keyUsed;

  String get magic => detectMagic(data.take(8).toList(growable: false));
}

/// 支持的解码方案；`auto` 会按「认出魔数优先」的顺序逐个试。
const List<String> artifactSchemes = <String>[
  'auto',
  'xxtea',
  'xor',
  'zlib',
  'gzip',
  'base64',
  'aes-cbc',
  'aes-ecb',
];

/// Cocos2d-x 默认的 XXTEA 密钥：引擎示例和大量 2dx 项目直接沿用它。
const String cocosDefaultXxteaKey = '2dxLua';

/// 一次解码尝试；解不出来返回 null。
DecodeOutcome? decodeArtifact(
  Uint8List input, {
  required String scheme,
  String key = '',
  String iv = '',
}) {
  switch (scheme) {
    case 'auto':
      return _autoDecode(input, key: key, iv: iv);
    case 'zlib':
      return _inflate(input, 'zlib');
    case 'gzip':
      return _gunzip(input);
    case 'base64':
      return _fromBase64(input);
    case 'xor':
      return _xorDecode(input, key);
    case 'xxtea':
      return _xxteaDecode(input, key);
    case 'aes-cbc':
      return _aesDecode(input, key, iv, cbc: true);
    case 'aes-ecb':
      return _aesDecode(input, key, iv, cbc: false);
    default:
      throw ArgumentError.value(scheme, 'scheme');
  }
}

/// 不解码，只对数据做个判断：是否压缩/加密，最可能的下一步是什么。
String suggestDecode(Uint8List head, {double? entropy}) {
  final String magic = detectMagic(head);
  if (magic.isNotEmpty) return 'already $magic';
  final double e = entropy ?? shannonEntropy(head.take(4096).toList());
  if (e > 7.6) return 'likely encrypted (entropy ${e.toStringAsFixed(2)})';
  if (e > 6.8) return 'likely compressed or encrypted';
  return 'plain or lightly obfuscated';
}

DecodeOutcome? _autoDecode(Uint8List input, {String key = '', String iv = ''}) {
  // 先试「已经是明文容器」的情况。
  final String magic = detectMagic(input.take(8).toList(growable: false));
  if (magic.isNotEmpty) {
    return DecodeOutcome(
      scheme: magic,
      data: input,
      note:
          'input already ${magic == 'elf' || magic == 'lua' ? 'readable' : magic}',
    );
  }
  // 压缩 → 文本 → XXTEA（默认密钥）→ XOR 单字节。
  final List<DecodeOutcome? Function()> attempts = <DecodeOutcome? Function()>[
    () => _inflate(input, 'zlib'),
    () => _gunzip(input),
    () => _fromBase64(input),
    () => _xxteaDecode(input, key.isEmpty ? cocosDefaultXxteaKey : key),
    () => _xorDecode(input, ''),
  ];
  DecodeOutcome? best;
  double bestScore = 0;
  for (final DecodeOutcome? Function() attempt in attempts) {
    final DecodeOutcome? outcome = attempt();
    if (outcome == null) continue;
    final double score = _score(outcome.data);
    if (score > bestScore) {
      bestScore = score;
      best = outcome;
    }
  }
  return bestScore >= 0.55 ? best : null;
}

/// 结果质量：认出魔数最高，其次是可打印比例。
double _score(Uint8List data) {
  if (data.isEmpty) return 0;
  final String magic = detectMagic(data.take(8).toList(growable: false));
  if (magic.isNotEmpty) return 1;
  final int sample = data.length > 4096 ? 4096 : data.length;
  int printable = 0;
  for (int i = 0; i < sample; i++) {
    final int b = data[i];
    if ((b >= 0x20 && b < 0x7f) || b == 0x0a || b == 0x0d || b == 0x09) {
      printable++;
    }
  }
  return printable / sample;
}

DecodeOutcome? _inflate(Uint8List input, String scheme) {
  try {
    final List<int> raw = ZLibDecoder().convert(input);
    return DecodeOutcome(scheme: scheme, data: Uint8List.fromList(raw));
  } catch (_) {
    return null;
  }
}

DecodeOutcome? _gunzip(Uint8List input) {
  try {
    final List<int> raw = gzip.decode(input);
    return DecodeOutcome(scheme: 'gzip', data: Uint8List.fromList(raw));
  } catch (_) {
    return null;
  }
}

DecodeOutcome? _fromBase64(Uint8List input) {
  try {
    final String text = utf8.decode(input, allowMalformed: false).trim();
    if (!RegExp(r'^[A-Za-z0-9+/\s\r\n=]+$').hasMatch(text)) return null;
    final Uint8List raw = base64Decode(text.replaceAll(RegExp(r'\s'), ''));
    if (raw.isEmpty) return null;
    return DecodeOutcome(scheme: 'base64', data: raw);
  } catch (_) {
    return null;
  }
}

DecodeOutcome? _xorDecode(Uint8List input, String keyText) {
  if (keyText.trim().isNotEmpty) {
    final int? key = _parseInt(keyText);
    if (key == null || key < 0 || key > 255) return null;
    return DecodeOutcome(
      scheme: 'xor',
      data: _xor(input, key),
      keyUsed: '0x${key.toRadixString(16).padLeft(2, '0')}',
    );
  }
  int bestKey = 0;
  double bestScore = 0;
  for (int key = 1; key < 256; key++) {
    final double score = _xorScore(_xor(input.take(4096).toList(), key));
    if (score > bestScore) {
      bestScore = score;
      bestKey = key;
    }
  }
  if (bestKey == 0 || bestScore < 0.45) return null;
  return DecodeOutcome(
    scheme: 'xor',
    data: _xor(input, bestKey),
    keyUsed: '0x${bestKey.toRadixString(16).padLeft(2, '0')}',
    note: 'single-byte xor guessed from the first 4 KB',
  );
}

Uint8List _xor(List<int> input, int key) {
  final Uint8List out = Uint8List(input.length);
  for (int i = 0; i < input.length; i++) {
    out[i] = input[i] ^ key;
  }
  return out;
}

DecodeOutcome? _xxteaDecode(Uint8List input, String keyText) {
  final Uint8List key = _keyBytes(keyText);
  if (key.length < 4) return null;
  // Cocos2d-x 变体：前 4 字节是原始长度，后面才是密文。
  if (input.length >= 12) {
    final int originalLength =
        input[0] | (input[1] << 8) | (input[2] << 16) | (input[3] << 24);
    final Uint8List body = input.sublist(4);
    final Uint8List? raw = xxteaDecrypt(body, key);
    if (raw != null &&
        originalLength > 0 &&
        originalLength <= raw.length &&
        originalLength <= 256 * 1024 * 1024) {
      final Uint8List cut = raw.sublist(0, originalLength);
      return DecodeOutcome(
        scheme: 'xxtea',
        data: cut,
        keyUsed: _keyLabel(keyText),
        note: 'cocos length header',
      );
    }
  }
  final Uint8List? raw = xxteaDecrypt(input, key);
  if (raw == null) return null;
  return DecodeOutcome(scheme: 'xxtea', data: raw, keyUsed: _keyLabel(keyText));
}

DecodeOutcome? _aesDecode(
  Uint8List input,
  String keyText,
  String ivText, {
  required bool cbc,
}) {
  final Uint8List key = _keyBytes(keyText);
  if (key.length != 16 && key.length != 24 && key.length != 32) return null;
  final Uint8List iv = ivText.trim().isEmpty
      ? Uint8List(16)
      : _keyBytes(ivText);
  if (iv.length != 16) return null;
  try {
    final BlockCipher cipher = cbc
        ? CBCBlockCipher(AESEngine())
        : ECBBlockCipher(AESEngine());
    final PaddedBlockCipherImpl impl = PaddedBlockCipherImpl(
      PKCS7Padding(),
      cipher,
    );
    impl.init(
      false,
      cbc
          ? PaddedBlockCipherParameters<CipherParameters?, CipherParameters?>(
              ParametersWithIV<KeyParameter>(KeyParameter(key), iv),
              null,
            )
          : PaddedBlockCipherParameters<CipherParameters?, CipherParameters?>(
              KeyParameter(key),
              null,
            ),
    );
    final Uint8List out = impl.process(input);
    if (out.isEmpty) return null;
    return DecodeOutcome(
      scheme: cbc ? 'aes-cbc' : 'aes-ecb',
      data: out,
      keyUsed: _keyLabel(keyText),
    );
  } catch (_) {
    return null;
  }
}

/// 密钥既可以是 `0x…` 十六进制，也可以是普通文本（utf8）。
Uint8List _keyBytes(String keyText) {
  final String text = keyText.trim();
  if (text.isEmpty) return Uint8List(0);
  if (text.startsWith('text:')) {
    return Uint8List.fromList(utf8.encode(text.substring(5)));
  }
  if (text.startsWith('0x') || text.startsWith('0X')) {
    return parseHexBytes(text.substring(2)) ?? Uint8List(0);
  }
  if (RegExp(r'^[0-9a-fA-F]+$').hasMatch(text) && text.length.isEven) {
    return parseHexBytes(text) ?? Uint8List(0);
  }
  return Uint8List.fromList(utf8.encode(text));
}

String _keyLabel(String keyText) =>
    keyText.trim().isEmpty ? '(default)' : keyText.trim();

int? _parseInt(String text) {
  final String t = text.trim();
  if (t.startsWith('0x') || t.startsWith('0X')) {
    return int.tryParse(t.substring(2), radix: 16);
  }
  return int.tryParse(t);
}

/// 文本里常见的片段：命中越多越像是「解对了」的脚本/配置。
const List<String> _textTokens = <String>[
  '#!/',
  'local ',
  'function',
  'return ',
  'print(',
  'import ',
  'require(',
  '--',
];

/// 单字节 XOR 猜键的打分：字母比例为主，出现空白加成，认出魔数直接封顶。
///
/// 只看「可打印」太宽松——错键也会得到一堆标点；只看字母又会被纯符号脚本骗过，
/// 因此把空白与已知魔数一起算进来。
double _xorScore(List<int> data) {
  if (data.isEmpty) return 0;
  if (detectMagic(data.take(8).toList(growable: false)).isNotEmpty) return 2;
  int letters = 0;
  bool hasSpace = false;
  for (final int b in data) {
    final bool isLetter = (b >= 0x41 && b <= 0x5a) || (b >= 0x61 && b <= 0x7a);
    if (isLetter) {
      letters++;
    } else if (b == 0x20 || b == 0x0a || b == 0x0d || b == 0x09) {
      hasSpace = true;
    }
  }
  final String text = String.fromCharCodes(data);
  int signals = 0;
  for (final String token in _textTokens) {
    if (text.contains(token)) signals++;
  }
  final double tokenBonus = (signals * 0.3).clamp(0, 0.6).toDouble();
  return letters / data.length + (hasSpace ? 0.1 : 0) + tokenBonus;
}

/// XXTEA 解密（标准实现）；长度不足或结果非法时返回 null。
///
/// 返回完整的 32 位词展开结果（末尾可能带 0 填充）：XXTEA 本身不存原文长度，
/// Cocos2d-x 把长度写在前 4 字节，由调用方截断。
///
/// 参考算法来自 Needham & Wheeler 的 XXTEA 参考实现，按 32 位小端词处理。
Uint8List? xxteaDecrypt(Uint8List data, Uint8List key) {
  if (data.length < 8 || key.length < 4) return null;
  final int n = (data.length + 3) ~/ 4;
  final List<int> v = List<int>.filled(n, 0);
  for (int i = 0; i < data.length; i++) {
    v[i >> 2] |= (data[i] & 0xff) << ((i & 3) * 8);
  }
  final List<int> k = List<int>.filled(4, 0);
  for (int i = 0; i < 4; i++) {
    k[i] = i * 4 < key.length
        ? (key[i * 4] & 0xff) |
              ((i * 4 + 1 < key.length ? key[i * 4 + 1] & 0xff : 0) << 8) |
              ((i * 4 + 2 < key.length ? key[i * 4 + 2] & 0xff : 0) << 16) |
              ((i * 4 + 3 < key.length ? key[i * 4 + 3] & 0xff : 0) << 24)
        : 0;
  }
  final int rounds = 6 + 52 ~/ n;
  int sum = (rounds * _delta) & 0xffffffff;
  int y = v[0];
  for (int round = 0; round < rounds; round++) {
    final int e = (sum >> 2) & 3;
    for (int p = n - 1; p >= 0; p--) {
      final int z = v[(p - 1 + n) % n];
      final int mx =
          ((((z >> 5) ^ (y << 2)) + ((y >> 3) ^ (z << 4))) ^
              ((sum ^ y) + (k[(p & 3) ^ e] ^ z))) &
          0xffffffff;
      v[p] = (v[p] - mx) & 0xffffffff;
      y = v[p];
    }
    sum = (sum - _delta) & 0xffffffff;
  }
  final Uint8List out = Uint8List(n * 4);
  for (int i = 0; i < out.length; i++) {
    out[i] = (v[i >> 2] >> ((i & 3) * 8)) & 0xff;
  }
  return out;
}

const int _delta = 0x9e3779b9;
