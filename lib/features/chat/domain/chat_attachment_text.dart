/// 把字节数写成人能读的体积，三个语言里单位一致，不再单独翻译。
String formatByteSize(int bytes) {
  if (bytes <= 0) return '大小未知';
  if (bytes >= 1 << 30) return '${(bytes / (1 << 30)).toStringAsFixed(2)} GB';
  if (bytes >= 1 << 20) return '${(bytes / (1 << 20)).toStringAsFixed(1)} MB';
  if (bytes >= 1 << 10) return '${(bytes / (1 << 10)).toStringAsFixed(1)} KB';
  return '$bytes B';
}

/// 文本附件在请求里的呈现。
///
/// 被截断时补一句分页读取指引：模型知道自己在看开头，也知道怎么读后面，
/// 而不是把开头当成全文。
String formatAttachmentText({
  required String name,
  required String content,
  int? totalBytes,
  int? inlineBytes,
  String? path,
}) {
  final String body = '文件 $name：\n```\n$content\n```';
  final int? total = totalBytes;
  final int? inline = inlineBytes;
  if (total == null || inline == null || total <= inline) return body;

  final String target = path == null || path.isEmpty ? name : path;
  return '$body\n\n'
      '（以上是开头 ${formatByteSize(inline)}，文件总大小 ${formatByteSize(total)}。'
      '需要后面的内容时，调用 local_file_inspect 并传入 path=$target 与 '
      'offset（字节偏移），它会返回该位置的文本片段与下一个 offset；'
      '不要猜测还没读到的部分。）';
}

/// 只给路径、不读内容的附件说明。
///
/// 这些文件在应用私有目录或体积过大，adb shell（uid 2000）读不到，
/// 必须交给应用内的工具处理。
String formatAttachmentReference({
  required String name,
  required String path,
  required int size,
}) =>
    '本地文件 $name（路径：$path，${formatByteSize(size)}）。'
    '该路径在应用沙箱内，adb shell（uid 2000）没有读取权限，'
    '不要用 adb_shell_exec 探测它。'
    '先用 local_file_inspect 确认内容与容器格式，'
    '文本类文件再传 offset 分页读取；'
    'payload.bin 或 OTA 压缩包用 ghost_lock_probe_profile 流式切分，'
    '单个 boot.img 才用 kernel_profile_import_start（上限 512 MiB）。';
