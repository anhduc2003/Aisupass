/// 仓库名是否合法。
///
/// GitHub 允许字母、数字、点、短横线和下划线；`.`、`..` 与以点开头的名字
/// 会被服务端拒绝或造成路径歧义，这里一并挡掉。长度上限取 GitHub 的 100。
bool isValidGithubRepoName(String value) {
  final String name = value.trim();
  if (name.isEmpty || name.length > 100) return false;
  if (name == '.' || name == '..') return false;
  if (name.startsWith('.') || name.startsWith('-')) return false;
  return RegExp(r'^[A-Za-z0-9._-]+$').hasMatch(name);
}

/// 仓库内路径是否合法：相对路径、无空段、不允许 `..`。
bool isValidGithubFilePath(String value) {
  final String path = value.trim();
  if (path.isEmpty || path.startsWith('/') || path.endsWith('/')) return false;
  final List<String> segments = path.split('/');
  return segments.every(
    (String segment) =>
        segment.isNotEmpty &&
        segment != '.' &&
        segment != '..' &&
        !segment.contains(r'\'),
  );
}

/// 把用户输入的路径规整成 GitHub 需要的相对路径。
String normalizeGithubFilePath(String value) =>
    value.trim().replaceAll(RegExp(r'^/+|/+$'), '');
