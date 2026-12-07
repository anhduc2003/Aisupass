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
