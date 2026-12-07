import 'package:Aisupass/features/github/domain/models/github_account.dart';

/// 校验 token 并读取账号信息。
abstract interface class GithubAuthRepository {
  /// 用 [token] 调 `GET /user`；token 无效时抛 `GithubException(unauthorized)`。
  Future<GithubAccount> fetchAccount(String token);
}
