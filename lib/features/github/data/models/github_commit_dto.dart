// ignore_for_file: invalid_annotation_target
import 'package:Aisupass/features/github/domain/models/github_commit.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_commit_dto.freezed.dart';
part 'github_commit_dto.g.dart';

/// `GET /repos/{owner}/{repo}/commits` 的列表项。
@freezed
abstract class GithubCommitDto with _$GithubCommitDto {
  const GithubCommitDto._();

  const factory GithubCommitDto({
    @JsonKey(fromJson: _asString) @Default('') String sha,
    @JsonKey(name: 'html_url', fromJson: _asString) @Default('') String htmlUrl,
    GithubCommitInfoDto? commit,
    GithubCommitUserDto? author,
  }) = _GithubCommitDto;

  factory GithubCommitDto.fromJson(Map<String, dynamic> json) =>
      _$GithubCommitDtoFromJson(json);

  GithubCommit toEntity() => GithubCommit(
    sha: sha,
    message: commit?.message ?? '',
    authorName: commit?.author?.name ?? author?.login ?? '',
    authorLogin: author?.login ?? '',
    authorAvatarUrl: author?.avatarUrl ?? '',
    date: _asDate(commit?.author?.date),
    htmlUrl: htmlUrl,
  );
}

/// Git 提交对象本身。
@freezed
abstract class GithubCommitInfoDto with _$GithubCommitInfoDto {
  const factory GithubCommitInfoDto({
    @JsonKey(fromJson: _asString) @Default('') String message,
    GithubCommitAuthorDto? author,
  }) = _GithubCommitInfoDto;

  factory GithubCommitInfoDto.fromJson(Map<String, dynamic> json) =>
      _$GithubCommitInfoDtoFromJson(json);
}

/// Git 提交的作者与时间。
@freezed
abstract class GithubCommitAuthorDto with _$GithubCommitAuthorDto {
  const factory GithubCommitAuthorDto({
    @JsonKey(fromJson: _asString) @Default('') String name,
    @JsonKey(fromJson: _asString) @Default('') String date,
  }) = _GithubCommitAuthorDto;

  factory GithubCommitAuthorDto.fromJson(Map<String, dynamic> json) =>
      _$GithubCommitAuthorDtoFromJson(json);
}

/// 提交在 GitHub 上的账号（可能为空，例如未绑定邮箱的提交）。
@freezed
abstract class GithubCommitUserDto with _$GithubCommitUserDto {
  const factory GithubCommitUserDto({
    @JsonKey(fromJson: _asString) @Default('') String login,
    @JsonKey(name: 'avatar_url', fromJson: _asString)
    @Default('')
    String avatarUrl,
  }) = _GithubCommitUserDto;

  factory GithubCommitUserDto.fromJson(Map<String, dynamic> json) =>
      _$GithubCommitUserDtoFromJson(json);
}

String _asString(Object? value) => value?.toString().trim() ?? '';

DateTime? _asDate(Object? value) {
  final String text = _asString(value);
  return text.isEmpty ? null : DateTime.tryParse(text)?.toLocal();
}
