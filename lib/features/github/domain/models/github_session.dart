import 'package:Aisupass/features/github/domain/models/github_account.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_session.freezed.dart';

/// 一次已校验的 GitHub 会话：token 只留在内存，持久化交给安全存储。
@freezed
abstract class GithubSession with _$GithubSession {
  const factory GithubSession({
    required String token,
    required GithubAccount account,
  }) = _GithubSession;
}
