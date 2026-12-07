import 'dart:convert';

import 'package:Aisupass/features/github/domain/enums/github_content_type.dart';

/// 解码后的文件内容。
class GithubDecodedContent {
  const GithubDecodedContent({
    this.text,
    this.isBinary = false,
    this.isTooLarge = false,
  });

  /// 可直接放进编辑器的文本；不可编辑时为 null。
  final String? text;

  /// 内容包含 NUL 或不是合法 UTF-8。
  final bool isBinary;

  /// 接口没有返回 base64 内容，通常是文件超过 1 MB。
  final bool isTooLarge;
}

/// 解码 Contents API 返回的 base64 内容。
///
/// 只有普通文件才尝试解码；符号链接与子模块没有可编辑文本。
GithubDecodedContent decodeGithubContent({
  required GithubContentType type,
  required String? content,
  required String encoding,
}) {
  if (type != GithubContentType.file) {
    return const GithubDecodedContent();
  }
  if (content == null || encoding != 'base64') {
    return const GithubDecodedContent(isTooLarge: true);
  }

  final String normalized = content.replaceAll(RegExp(r'\s'), '');
  final List<int> bytes;
  try {
    bytes = base64.decode(normalized);
  } on FormatException {
    return const GithubDecodedContent(isBinary: true);
  }

  if (bytes.contains(0)) {
    return const GithubDecodedContent(isBinary: true);
  }
  try {
    return GithubDecodedContent(text: utf8.decode(bytes));
  } on FormatException {
    return const GithubDecodedContent(isBinary: true);
  }
}
