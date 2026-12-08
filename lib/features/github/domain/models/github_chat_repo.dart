import 'package:Aisupass/features/github/domain/models/github_repo.dart';

/// 聊天里选中的仓库：只保留调用工具需要的字段，随对话一起持久化。
class GithubChatRepo {
  const GithubChatRepo({
    required this.fullName,
    required this.defaultBranch,
    this.isPrivate = false,
  });

  final String fullName;
  final String defaultBranch;
  final bool isPrivate;

  String get owner => fullName.contains('/') ? fullName.split('/').first : '';

  String get name =>
      fullName.contains('/') ? fullName.split('/').last : fullName;

  factory GithubChatRepo.fromRepo(GithubRepo repo) => GithubChatRepo(
    fullName: repo.fullName,
    defaultBranch: repo.defaultBranch,
    isPrivate: repo.isPrivate,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'fullName': fullName,
    'defaultBranch': defaultBranch,
    'isPrivate': isPrivate,
  };

  static GithubChatRepo? fromJson(Map<String, Object?> json) {
    final Object? fullName = json['fullName'];
    if (fullName is! String || !fullName.contains('/')) return null;
    final Object? branch = json['defaultBranch'];
    return GithubChatRepo(
      fullName: fullName,
      defaultBranch: branch is String && branch.isNotEmpty ? branch : 'main',
      isPrivate: json['isPrivate'] == true,
    );
  }

  /// 接受 `owner/name` 或完整仓库 URL；供工具参数与输入框共用。
  static GithubChatRepo? parse(String text) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return null;
    final RegExpMatch? match = RegExp(
      r'^(?:https?://github\.com/)?([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+?)(?:\.git)?/?$',
    ).firstMatch(trimmed);
    if (match == null) return null;
    return GithubChatRepo(
      fullName: '${match.group(1)}/${match.group(2)}',
      defaultBranch: 'main',
    );
  }

  @override
  String toString() => fullName;
}
