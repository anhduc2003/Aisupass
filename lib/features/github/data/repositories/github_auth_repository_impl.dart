import 'package:Aisupass/features/github/data/datasources/github_api_datasource.dart';
import 'package:Aisupass/features/github/domain/models/github_account.dart';
import 'package:Aisupass/features/github/domain/repositories/github_auth_repository.dart';
import 'package:dio/dio.dart';

/// 用临时数据源校验候选 token，避免未校验的 token 进入仓储缓存。
class GithubAuthRepositoryImpl implements GithubAuthRepository {
  const GithubAuthRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<GithubAccount> fetchAccount(String token) {
    return GithubApiDatasource(dio: _dio, token: token.trim()).fetchAccount();
  }
}
