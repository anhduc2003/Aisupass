// ignore_for_file: invalid_annotation_target
import 'package:Aisupass/features/github/data/models/github_content_dto.dart';
import 'package:Aisupass/features/github/domain/models/github_file_change.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_write_response_dto.freezed.dart';
part 'github_write_response_dto.g.dart';

/// 新建 / 更新 / 删除文件接口的响应。
@freezed
abstract class GithubWriteResponseDto with _$GithubWriteResponseDto {
  const GithubWriteResponseDto._();

  const factory GithubWriteResponseDto({
    GithubContentDto? content,
    GithubCommitRefDto? commit,
  }) = _GithubWriteResponseDto;

  factory GithubWriteResponseDto.fromJson(Map<String, dynamic> json) =>
      _$GithubWriteResponseDtoFromJson(json);

  GithubFileCommit toEntity() => GithubFileCommit(
    sha: commit?.sha ?? '',
    htmlUrl: commit?.htmlUrl ?? '',
    message: commit?.message ?? '',
  );
}

/// 写操作返回的提交信息。
@freezed
abstract class GithubCommitRefDto with _$GithubCommitRefDto {
  const factory GithubCommitRefDto({
    @JsonKey(fromJson: _asString) @Default('') String sha,
    @JsonKey(name: 'html_url', fromJson: _asString) @Default('') String htmlUrl,
    @JsonKey(fromJson: _asString) @Default('') String message,
  }) = _GithubCommitRefDto;

  factory GithubCommitRefDto.fromJson(Map<String, dynamic> json) =>
      _$GithubCommitRefDtoFromJson(json);
}

String _asString(Object? value) => value?.toString().trim() ?? '';
