import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_requests.freezed.dart';

/// 拉取目录内容的参数。
@freezed
abstract class GithubContentsRequest with _$GithubContentsRequest {
  const factory GithubContentsRequest({
    required String fullName,
    @Default('') String path,
    required String branch,
  }) = _GithubContentsRequest;
}

/// 拉取单文件内容的参数。
@freezed
abstract class GithubFileRequest with _$GithubFileRequest {
  const factory GithubFileRequest({
    required String fullName,
    required String path,
    required String branch,
  }) = _GithubFileRequest;
}

/// 拉取提交列表的参数。
@freezed
abstract class GithubCommitsRequest with _$GithubCommitsRequest {
  const factory GithubCommitsRequest({
    required String fullName,
    required String branch,
    @Default('') String path,
    @Default(1) int page,
  }) = _GithubCommitsRequest;
}

/// 拉取 README 的参数。
@freezed
abstract class GithubReadmeRequest with _$GithubReadmeRequest {
  const factory GithubReadmeRequest({
    required String fullName,
    required String branch,
  }) = _GithubReadmeRequest;
}
