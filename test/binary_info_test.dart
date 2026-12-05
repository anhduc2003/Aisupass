import 'dart:io';
import 'dart:typed_data';

import 'package:Aisupass/features/binary/domain/models/artifact_codecs.dart';
import 'package:Aisupass/features/binary/domain/models/binary_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/api.dart';
import 'package:pointycastle/block/aes.dart';
import 'package:pointycastle/block/modes/cbc.dart';
import 'package:pointycastle/padded_block_cipher/padded_block_cipher_impl.dart';
import 'package:pointycastle/paddings/pkcs7.dart';

Uint8List _aesEncrypt(Uint8List data, Uint8List key, Uint8List iv) {
  final PaddedBlockCipherImpl impl = PaddedBlockCipherImpl(
    PKCS7Padding(),
    CBCBlockCipher(AESEngine()),
  );
  impl.init(
    true,
    PaddedBlockCipherParameters<CipherParameters?, CipherParameters?>(
      ParametersWithIV<KeyParameter>(KeyParameter(key), iv),
      null,
    ),
  );
  return impl.process(data);
}

Uint8List _xxteaEncrypt(Uint8List data, Uint8List key) {
  final int n = (data.length + 3) ~/ 4;
  final List<int> v = List<int>.filled(n, 0);
  for (int i = 0; i < data.length; i++) {
    v[i >> 2] |= (data[i] & 0xff) << ((i & 3) * 8);
  }
  if (n < 2) return data;
  final List<int> k = List<int>.filled(4, 0);
  for (int i = 0; i < 4; i++) {
    k[i] = i * 4 < key.length
        ? (key[i * 4] & 0xff) |
              ((i * 4 + 1 < key.length ? key[i * 4 + 1] & 0xff : 0) << 8) |
              ((i * 4 + 2 < key.length ? key[i * 4 + 2] & 0xff : 0) << 16) |
              ((i * 4 + 3 < key.length ? key[i * 4 + 3] & 0xff : 0) << 24)
        : 0;
  }
  const int delta = 0x9e3779b9;
  final int rounds = 6 + 52 ~/ n;
  int sum = 0;
  int z = v[n - 1];
  for (int round = 0; round < rounds; round++) {
    sum = (sum + delta) & 0xffffffff;
    final int e = (sum >> 2) & 3;
    for (int p = 0; p < n; p++) {
      final int y = v[(p + 1) % n];
      final int mx =
          ((((z >> 5) ^ (y << 2)) + ((y >> 3) ^ (z << 4))) ^
          ((sum ^ y) + (k[(p & 3) ^ e] ^ z)));
      v[p] = (v[p] + mx) & 0xffffffff;
      z = v[p];
    }
  }
  final Uint8List out = Uint8List(n * 4);
  for (int i = 0; i < out.length; i++) {
    out[i] = (v[i >> 2] >> ((i & 3) * 8)) & 0xff;
  }
  return out;
}

void main() {
  group('ELF', () {
    test('parses a real ELF header and sections', () async {
      final File file = File('/bin/ls');
      if (!file.existsSync()) return;
      final Uint8List bytes = await file.readAsBytes();
      final ElfHeader? header = parseElfHeader(bytes);
      expect(header, isNotNull);
      expect(header!.is64, isTrue);
      expect(header.machineName, isNotEmpty);
      expect(header.sectionCount, greaterThan(10));

      final Uint8List table = Uint8List.sublistView(
        bytes,
        header.sectionOffset,
        header.sectionOffset + header.sectionEntrySize * header.sectionCount,
      );
      final List<ElfSection> sections = parseSectionHeaders(table, header);
      expect(sections, isNotEmpty);
      final ElfSection names = sections[header.sectionNameIndex];
      final Uint8List shstr = Uint8List.sublistView(
        bytes,
        names.offset,
        names.offset + names.size,
      );
      final List<ElfSection> named = nameSections(sections, shstr);
      expect(named.map((ElfSection s) => s.name), contains('.text'));
      expect(named.map((ElfSection s) => s.name), contains('.dynsym'));

      final ElfSection dynsym = named.firstWhere(
        (ElfSection s) => s.name == '.dynsym',
      );
      final ElfSection dynstr = named[dynsym.link];
      final List<ElfSymbol> symbols = parseSymbols(
        Uint8List.sublistView(
          bytes,
          dynsym.offset,
          dynsym.offset + dynsym.size,
        ),
        Uint8List.sublistView(
          bytes,
          dynstr.offset,
          dynstr.offset + dynstr.size,
        ),
        is64: true,
        littleEndian: true,
      );
      expect(symbols, isNotEmpty);
      expect(symbols.every((ElfSymbol s) => s.name.isNotEmpty), isTrue);
    });

    test('rejects non-ELF input', () {
      expect(parseElfHeader(Uint8List.fromList(<int>[0, 1, 2, 3])), isNull);
    });
  });

  group('Lua', () {
    test('detects bytecode and source', () {
      final Uint8List bytecode = Uint8List.fromList(<int>[
        0x1b,
        0x4c,
        0x75,
        0x61,
        0x54,
      ]);
      expect(parseLuaHeader(bytecode)?.version, '5.4');
      expect(parseLuaHeader(bytecode)?.isBytecode, isTrue);

      final Uint8List jit = Uint8List.fromList(<int>[0x1b, 0x4c, 0x4a, 2]);
      expect(parseLuaHeader(jit)?.isLuaJit, isTrue);

      final Uint8List source = Uint8List.fromList(
        'local function main()\n  print(1)\nend\n'.codeUnits,
      );
      expect(parseLuaHeader(source)?.isBytecode, isFalse);
    });
  });

  group('codecs', () {
    test('xxtea decrypts what the inverse encrypts', () {
      final Uint8List key = Uint8List.fromList('xxtea-key-123456'.codeUnits);
      final Uint8List plain = Uint8List.fromList(
        'local function patch() end'.codeUnits,
      );
      final Uint8List encrypted = _xxteaEncrypt(plain, key);
      final BytesBuilder cocos = BytesBuilder()
        ..add(<int>[
          plain.length & 0xff,
          (plain.length >> 8) & 0xff,
          (plain.length >> 16) & 0xff,
          (plain.length >> 24) & 0xff,
        ])
        ..add(encrypted);
      final DecodeOutcome? outcome = decodeArtifact(
        cocos.takeBytes(),
        scheme: 'xxtea',
        key: 'xxtea-key-123456',
      );
      expect(outcome, isNotNull);
      expect(String.fromCharCodes(outcome!.data), 'local function patch() end');
    });

    test('xor auto-detects a single-byte key', () {
      final Uint8List plain = Uint8List.fromList(
        '#!/bin/sh\necho hi\n'.codeUnits,
      );
      final Uint8List encrypted = Uint8List.fromList(
        plain.map((int b) => b ^ 0x33).toList(),
      );
      final DecodeOutcome? outcome = decodeArtifact(encrypted, scheme: 'xor');
      expect(outcome, isNotNull);
      expect(String.fromCharCodes(outcome!.data), contains('echo hi'));
    });

    test('zlib round-trips', () {
      final List<int> compressed = zlib.encode('hello world'.codeUnits);
      final DecodeOutcome? outcome = decodeArtifact(
        Uint8List.fromList(compressed),
        scheme: 'zlib',
      );
      expect(String.fromCharCodes(outcome!.data), 'hello world');
    });

    test('AES round-trips with pointycastle', () {
      final Uint8List key = Uint8List.fromList(
        List<int>.generate(16, (i) => i),
      );
      final Uint8List iv = Uint8List.fromList(
        List<int>.generate(16, (i) => 15 - i),
      );
      final Uint8List encrypted = _aesEncrypt(
        Uint8List.fromList('secret script'.codeUnits),
        key,
        iv,
      );
      final DecodeOutcome? outcome = decodeArtifact(
        encrypted,
        scheme: 'aes-cbc',
        key: toHex(key).replaceAll(' ', ''),
        iv: toHex(iv).replaceAll(' ', ''),
      );
      expect(outcome, isNotNull);
      expect(String.fromCharCodes(outcome!.data), 'secret script');
    });

    test('hex helpers parse and render', () {
      expect(parseHexBytes('90 90')!.toList(), <int>[0x90, 0x90]);
      expect(parseHexBytes('zz'), isNull);
      expect(toHex(<int>[0x4b, 0x0a]), '4b 0a');
      expect(
        hexDump(<int>[0x41, 0x42], baseOffset: 0x10),
        contains('00000010'),
      );
    });

    test('entropy tells random-looking data apart', () {
      final Uint8List zeros = Uint8List(1024);
      expect(shannonEntropy(zeros), 0);
      final Uint8List varied = Uint8List.fromList(
        List<int>.generate(1024, (i) => i % 256),
      );
      expect(shannonEntropy(varied), greaterThan(7));
    });
  });
}
