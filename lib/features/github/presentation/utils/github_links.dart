import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// GitHub 相关外链。
abstract final class GithubLinks {
  /// 新建 classic token 页，默认勾上 `repo`、`read:user` 与 `delete_repo`。
  static const String newToken =
      'https://github.com/settings/tokens/new?scopes=repo,read:user,delete_repo&description=AiSuPass';

  /// 把仓库内 Markdown 的相对链接解析成 GitHub 页面地址。
  ///
  /// 绝对链接原样返回；纯锚点或越出仓库根的路径返回 null。目录链接也
  /// 指向 `blob`，GitHub 会负责展示目录内容。
  static String? resolveMarkdownLink({
    required String href,
    required String fullName,
    required String branch,
    required String sourcePath,
  }) {
    final String trimmed = href.trim();
    if (trimmed.isEmpty || trimmed == '#') return null;
    final Uri? uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    if (uri.hasScheme) return trimmed;
    if (trimmed.startsWith('//')) return 'https:$trimmed';
    if (uri.path.isEmpty) return null;

    final List<String> segments = <String>[
      if (!uri.path.startsWith('/')) ..._sourceDirectory(sourcePath).split('/'),
      ...uri.path.split('/'),
    ];
    final List<String> normalized = <String>[];
    for (final String raw in segments) {
      final String segment = _decodeSegment(raw);
      if (segment.isEmpty || segment == '.') continue;
      if (segment == '..') {
        if (normalized.isEmpty) return null;
        normalized.removeLast();
        continue;
      }
      normalized.add(segment);
    }
    if (normalized.isEmpty) return null;

    final String ref = branch.isEmpty ? 'HEAD' : Uri.encodeComponent(branch);
    final String path = normalized.map(Uri.encodeComponent).join('/');
    final String fragment = uri.fragment.isEmpty ? '' : '#${uri.fragment}';
    return 'https://github.com/$fullName/blob/$ref/$path$fragment';
  }

  static String _sourceDirectory(String path) {
    final int index = path.lastIndexOf('/');
    return index <= 0 ? '' : path.substring(0, index);
  }

  static String _decodeSegment(String value) {
    try {
      return Uri.decodeComponent(value);
    } on FormatException {
      return value;
    }
  }
}

/// 在外部浏览器打开 [url]；失败时给出轻提示。
Future<void> openExternalLink(
  BuildContext context,
  String url, {
  String? failureMessage,
}) async {
  final Uri? uri = Uri.tryParse(url.trim());
  if (uri == null || !uri.hasScheme) return;
  bool opened = false;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    ToastMessage.error(
      failureMessage ?? context.l10n.githubOpenTokenPageFailed,
    );
  }
}

/// 复制文本并提示。
Future<void> copyGithubText(
  BuildContext context,
  String value,
  String message,
) async {
  await Clipboard.setData(ClipboardData(text: value));
  if (context.mounted) ToastMessage.success(message);
}

/// 打开仓库内文件的 GitHub 页面。
String githubFileUrl(String fullName, String path, String branch) {
  final String encodedPath = path.split('/').map(Uri.encodeComponent).join('/');
  final String ref = branch.isEmpty ? 'HEAD' : Uri.encodeComponent(branch);
  return 'https://github.com/$fullName/blob/$ref/$encodedPath';
}
