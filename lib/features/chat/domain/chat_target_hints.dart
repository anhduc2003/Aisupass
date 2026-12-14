import 'package:Aisupass/features/github/domain/models/github_chat_repo.dart';

/// GitHub 路径里不是用户仓库的固定段；出现在第一段时不要当成 owner。
const Set<String> _nonRepoOwners = <String>{
  'about',
  'android',
  'app',
  'apps',
  'assets',
  'build',
  'collections',
  'customer-stories',
  'docs',
  'enterprise',
  'explore',
  'features',
  'github',
  'ios',
  'lib',
  'linux',
  'login',
  'macos',
  'marketplace',
  'node_modules',
  'notifications',
  'orgs',
  'packages',
  'pricing',
  'readme',
  'resources',
  'search',
  'security',
  'settings',
  'site',
  'solutions',
  'sponsors',
  'src',
  'team',
  'test',
  'tests',
  'topics',
  'trending',
  'users',
  'windows',
};

final RegExp _fileLikeRepo = RegExp(
  r'\.(?:dart|kt|java|so|apk|md|json|ya?ml|txt|xml|gradle|lock|png|jpg|zip)$',
  caseSensitive: false,
);

final RegExp _githubUrl = RegExp(
  r'https?://(?:www\.)?github\.com/([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)',
  caseSensitive: false,
);

final RegExp _githubBareUrl = RegExp(
  r'(?:^|\s)(?:www\.)?github\.com/([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)',
  caseSensitive: false,
);

final RegExp _labelledRepo = RegExp(
  r'(?:^|\s)(?:repo(?:sitory)?|github)\s*[:=]?\s*'
  r'([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)',
  caseSensitive: false,
);

final RegExp _backtickedRepo = RegExp(r'`([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)`');

final RegExp _bareRepo = RegExp(r'^([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)$');

final RegExp _barePackage = RegExp(
  r'^[a-zA-Z][a-zA-Z0-9_]*(?:\.[a-zA-Z][a-zA-Z0-9_]*){2,}$',
);

final RegExp _labelledPackage = RegExp(
  r'(?:^|\s)(?:package|app|ứng dụng)\s*[:=]?\s*`?'
  r'([a-zA-Z][a-zA-Z0-9_]*(?:\.[a-zA-Z][a-zA-Z0-9_]*){2,})`?',
  caseSensitive: false,
);

/// 从一条用户消息里取出显式写出的 GitHub 仓库。
///
/// 只接受四种明确写法：GitHub URL、`repo: owner/name`、反引号包起来的
/// `owner/name`，以及整条消息就是 `owner/name`。刻意不做模糊匹配——把普通
/// 路径（`lib/features`）误当成仓库比不识别更糟。
GithubChatRepo? repoHintFromMessage(String text) {
  final String trimmed = text.trim();
  if (trimmed.isEmpty) return null;

  final RegExpMatch? url =
      _githubUrl.firstMatch(trimmed) ?? _githubBareUrl.firstMatch(trimmed);
  if (url != null) return _validated(url.group(1), url.group(2));

  final RegExpMatch? labelled = _labelledRepo.firstMatch(trimmed);
  if (labelled != null) {
    final List<String> parts = labelled.group(1)!.split('/');
    return _validated(parts.first, parts.last);
  }

  final RegExpMatch? backticked = _backtickedRepo.firstMatch(trimmed);
  if (backticked != null) {
    final List<String> parts = backticked.group(1)!.split('/');
    return _withoutFileEnding(_validated(parts.first, parts.last));
  }

  final RegExpMatch? bare = _bareRepo.firstMatch(trimmed);
  if (bare != null) {
    return _withoutFileEnding(_validated(bare.group(1), bare.group(2)));
  }

  return null;
}

/// 从一条用户消息里取出显式写出的 Android 包名。
///
/// 只接受整条消息就是包名，或 `package:` / `app:` / `ứng dụng:` 后面的包名；
/// 要求至少三段，避免把 `flutter.dev`、文件扩展名之类误当成包。
String? androidPackageFromMessage(String text) {
  final String trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  if (_barePackage.hasMatch(trimmed)) return trimmed;
  return _labelledPackage.firstMatch(trimmed)?.group(1);
}

GithubChatRepo? _validated(String? owner, String? repo) {
  if (owner == null || repo == null) return null;
  if (_nonRepoOwners.contains(owner.toLowerCase())) return null;
  return GithubChatRepo.parse('$owner/$repo');
}

GithubChatRepo? _withoutFileEnding(GithubChatRepo? repo) {
  if (repo == null) return null;
  return _fileLikeRepo.hasMatch(repo.name) ? null : repo;
}
