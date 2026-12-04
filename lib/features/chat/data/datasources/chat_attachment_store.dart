import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'package:Aisupass/features/chat/domain/models/chat_attachment.dart';

/// 图片进入请求的体积上限；更大的图片在发送前自动缩小。
const int maxChatImageBytes = 24 << 20;

/// 文本附件内联进请求的上限；更大的文本只内联开头一段，其余用
/// `local_file_inspect` 分页读取，不再因为体积被整份丢掉。
const int maxChatInlineTextBytes = 400 << 10;

/// 超过这个体积的附件不再复制进应用目录，直接引用原路径。
///
/// 复制是为了让附件在原文件被移动或删除后仍然可用；几个 GB 的文件复制一次
/// 只会白占空间，因此大文件只记路径。
const int maxChatAttachCopyBytes = 64 << 20;

/// 单条消息的附件数量上限。
const int maxChatAttachments = 20;

/// 判断文件类型时读取的字节数。
const int _sniffBytes = 8 << 10;

/// 按图片处理的扩展名；其余文件靠内容嗅探区分文本与二进制。
const Set<String> chatImageExtensions = <String>{
  'png',
  'jpg',
  'jpeg',
  'webp',
  'gif',
  'bmp',
  'heic',
  'heif',
};

/// 是否是图片文件名。
bool isImageAttachmentName(String name) =>
    chatImageExtensions.contains(_extensionOf(name));

/// 内容是否像文本：含 NUL 或成片的控制字符就按二进制处理。
///
/// 不靠扩展名：`.sh`、`.kt`、`.dart` 这类源码与无扩展名配置文件都该按文本发送。
bool looksLikeTextBytes(List<int> bytes) {
  if (bytes.isEmpty) return false;
  int control = 0;
  for (final int byte in bytes) {
    if (byte == 0) return false;
    if (byte < 0x09) return false;
    if (byte >= 0x0e && byte < 0x20) control++;
  }
  return control * 100 <= bytes.length;
}

String _extensionOf(String name) {
  final String lower = name.toLowerCase();
  final int dot = lower.lastIndexOf('.');
  return dot >= 0 ? lower.substring(dot + 1) : '';
}

/// 附件落盘：自动判断类型，文本与图片复制到应用私有目录，大文件与二进制
/// 只保留原始路径。
class ChatAttachmentStore {
  const ChatAttachmentStore();

  Future<ChatAttachment?> save(PlatformFile file) async {
    final String name = file.name.trim();
    if (name.isEmpty) return null;

    final ChatAttachmentKind kind = await classify(file);
    final String originalPath = file.path?.trim() ?? '';

    // 图片与文本在本地上限内复制一份，避免用户移走原文件后附件失效。
    final bool copy =
        kind != ChatAttachmentKind.binary &&
        file.size <= maxChatAttachCopyBytes;
    if (!copy) {
      if (originalPath.isEmpty) return null;
      return ChatAttachment(
        id: const Uuid().v4(),
        name: name,
        path: originalPath,
        mimeType: kind == ChatAttachmentKind.text
            ? 'text/plain'
            : 'application/octet-stream',
        size: file.size,
        kind: kind == ChatAttachmentKind.text
            ? ChatAttachmentKind.text
            : ChatAttachmentKind.binary,
      );
    }

    try {
      final Directory root = await getApplicationSupportDirectory();
      final Directory target = Directory(
        '${root.path}${Platform.pathSeparator}chat_attachments',
      );
      if (!await target.exists()) {
        await target.create(recursive: true);
      }

      final String id = const Uuid().v4();
      final File copyTo = File(
        '${target.path}${Platform.pathSeparator}${id}_${_sanitize(name)}',
      );
      if (originalPath.isNotEmpty) {
        await File(originalPath).copy(copyTo.path);
      } else {
        final List<int>? bytes = file.bytes;
        if (bytes == null || bytes.isEmpty) return null;
        await copyTo.writeAsBytes(bytes, flush: true);
      }

      return ChatAttachment(
        id: id,
        name: name,
        path: copyTo.path,
        mimeType: _mimeType(name, kind),
        size: file.size,
        kind: kind,
      );
    } on FileSystemException {
      return null;
    }
  }

  /// 判断附件类型：图片看扩展名，其余读开头一段字节判断是不是文本。
  Future<ChatAttachmentKind> classify(PlatformFile file) async {
    if (isImageAttachmentName(file.name)) return ChatAttachmentKind.image;
    final List<int>? head = await _readHead(file);
    if (head == null || head.isEmpty) return ChatAttachmentKind.binary;
    return looksLikeTextBytes(head)
        ? ChatAttachmentKind.text
        : ChatAttachmentKind.binary;
  }

  Future<List<int>?> _readHead(PlatformFile file) async {
    try {
      final String path = file.path ?? '';
      if (path.isNotEmpty) {
        final RandomAccessFile reader = await File(path).open();
        try {
          return await reader.read(_sniffBytes);
        } finally {
          await reader.close();
        }
      }
      final List<int>? bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) return null;
      return bytes.length > _sniffBytes ? bytes.sublist(0, _sniffBytes) : bytes;
    } catch (_) {
      return null;
    }
  }

  /// 文件名里不能出现路径分隔符，统一替换成下划线。
  String _sanitize(String name) =>
      name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

  String _mimeType(String name, ChatAttachmentKind kind) {
    if (kind == ChatAttachmentKind.text) return 'text/plain';
    if (kind == ChatAttachmentKind.binary) return 'application/octet-stream';
    final String lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.bmp')) return 'image/bmp';
    if (lower.endsWith('.heic') || lower.endsWith('.heif')) return 'image/heic';
    return 'image/jpeg';
  }
}
