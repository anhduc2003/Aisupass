// ignore_for_file: invalid_annotation_target
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_repo_dto.freezed.dart';
part 'github_repo_dto.g.dart';

/// 仓库接口（列表项或单个仓库）的响应。
@freezed
abstract class GithubRepoDto with _$GithubRepoDto {
  const GithubRepoDto._();

  const factory GithubRepoDto({
    @JsonKey(fromJson: _asInt) @Default(0) int id,
    @JsonKey(fromJson: _asString) @Default('') String name,
    @JsonKey(name: 'full_name', fromJson: _asString)
    @Default('')
    String fullName,
    @JsonKey(fromJson: _asString) @Default('') String description,
    @JsonKey(fromJson: _asBool) @Default(false) bool private,
    @JsonKey(fromJson: _asBool) @Default(false) bool fork,
    @JsonKey(fromJson: _asBool) @Default(false) bool archived,
    @JsonKey(name: 'default_branch', fromJson: _asString)
    @Default('')
    String defaultBranch,
    @JsonKey(fromJson: _asString) @Default('') String language,
    @JsonKey(name: 'stargazers_count', fromJson: _asInt) @Default(0) int stars,
    @JsonKey(name: 'forks_count', fromJson: _asInt) @Default(0) int forks,
    @JsonKey(name: 'open_issues_count', fromJson: _asInt)
    @Default(0)
    int openIssues,
    @JsonKey(fromJson: _asInt) @Default(0) int size,
    @JsonKey(name: 'html_url', fromJson: _asString) @Default('') String htmlUrl,
    @JsonKey(name: 'clone_url', fromJson: _asString)
    @Default('')
    String cloneUrl,
    @JsonKey(name: 'ssh_url', fromJson: _asString) @Default('') String sshUrl,
    @JsonKey(fromJson: _asString) @Default('') String homepage,
    @JsonKey(name: 'updated_at') String? updatedAt,
    @JsonKey(name: 'pushed_at') String? pushedAt,
    GithubRepoOwnerDto? owner,
    GithubPermissionsDto? permissions,
  }) = _GithubRepoDto;

  factory GithubRepoDto.fromJson(Map<String, dynamic> json) =>
      _$GithubRepoDtoFromJson(json);

  GithubRepo toEntity() => GithubRepo(
    id: id,
    name: name,
    fullName: fullName,
    owner: owner?.login ?? '',
    ownerAvatarUrl: owner?.avatarUrl ?? '',
    description: description,
    isPrivate: private,
    isFork: fork,
    isArchived: archived,
    defaultBranch: defaultBranch,
    language: language,
    stars: stars,
    forks: forks,
    openIssues: openIssues,
    sizeKb: size,
    htmlUrl: htmlUrl,
    cloneUrl: cloneUrl,
    sshUrl: sshUrl,
    homepage: homepage,
    canPush: permissions?.push ?? false,
    canAdmin: permissions?.admin ?? false,
    updatedAt: _asDate(updatedAt),
    pushedAt: _asDate(pushedAt),
  );
}

/// 仓库归属账号。
@freezed
abstract class GithubRepoOwnerDto with _$GithubRepoOwnerDto {
  const factory GithubRepoOwnerDto({
    @JsonKey(fromJson: _asString) @Default('') String login,
    @JsonKey(name: 'avatar_url', fromJson: _asString)
    @Default('')
    String avatarUrl,
  }) = _GithubRepoOwnerDto;

  factory GithubRepoOwnerDto.fromJson(Map<String, dynamic> json) =>
      _$GithubRepoOwnerDtoFromJson(json);
}

/// 当前 token 对该仓库的权限。
@freezed
abstract class GithubPermissionsDto with _$GithubPermissionsDto {
  const factory GithubPermissionsDto({
    @JsonKey(fromJson: _asBool) @Default(false) bool admin,
    @JsonKey(fromJson: _asBool) @Default(false) bool push,
    @JsonKey(fromJson: _asBool) @Default(false) bool pull,
  }) = _GithubPermissionsDto;

  factory GithubPermissionsDto.fromJson(Map<String, dynamic> json) =>
      _$GithubPermissionsDtoFromJson(json);
}

/// `GET /search/repositories` 的响应。
@freezed
abstract class GithubSearchDto with _$GithubSearchDto {
  const GithubSearchDto._();

  const factory GithubSearchDto({
    @JsonKey(name: 'total_count', fromJson: _asInt) @Default(0) int totalCount,
    @Default(<GithubRepoDto>[]) List<GithubRepoDto> items,
  }) = _GithubSearchDto;

  factory GithubSearchDto.fromJson(Map<String, dynamic> json) =>
      _$GithubSearchDtoFromJson(json);
}

String _asString(Object? value) => value?.toString().trim() ?? '';

int _asInt(Object? value) => switch (value) {
  final int number => number,
  final num number => number.toInt(),
  final String text => int.tryParse(text) ?? 0,
  _ => 0,
};

bool _asBool(Object? value) => switch (value) {
  final bool flag => flag,
  final num number => number != 0,
  final String text => text.toLowerCase() == 'true',
  _ => false,
};

DateTime? _asDate(Object? value) {
  final String text = _asString(value);
  return text.isEmpty ? null : DateTime.tryParse(text)?.toLocal();
}
