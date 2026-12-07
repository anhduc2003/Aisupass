import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_file_change.freezed.dart';

/// 新建或更新一个文件。[sha] 为空表示新建。
@freezed
abstract class GithubFileChange with _$GithubFileChange {
  const factory GithubFileChange({
    required String fullName,
    required String path,
    required String branch,
    required String content,
    required String message,
    String? sha,
  }) = _GithubFileChange;
}

/// 删除一个文件。
@freezed
abstract class GithubFileDeletion with _$GithubFileDeletion {
  const factory GithubFileDeletion({
    required String fullName,
    required String path,
    required String branch,
    required String sha,
    required String message,
  }) = _GithubFileDeletion;
}

/// 提交成功后的结果。
@freezed
abstract class GithubFileCommit with _$GithubFileCommit {
  const GithubFileCommit._();

  const factory GithubFileCommit({
    required String sha,
    @Default('') String htmlUrl,
    @Default('') String message,
  }) = _GithubFileCommit;

  String get shortSha => sha.length <= 7 ? sha : sha.substring(0, 7);
}
