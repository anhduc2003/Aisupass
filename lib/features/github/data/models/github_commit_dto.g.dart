// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_commit_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GithubCommitDto _$GithubCommitDtoFromJson(
  Map<String, dynamic> json,
) => _GithubCommitDto(
  sha: json['sha'] == null ? '' : _asString(json['sha']),
  htmlUrl: json['html_url'] == null ? '' : _asString(json['html_url']),
  commit: json['commit'] == null
      ? null
      : GithubCommitInfoDto.fromJson(json['commit'] as Map<String, dynamic>),
  author: json['author'] == null
      ? null
      : GithubCommitUserDto.fromJson(json['author'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GithubCommitDtoToJson(_GithubCommitDto instance) =>
    <String, dynamic>{
      'sha': instance.sha,
      'html_url': instance.htmlUrl,
      'commit': instance.commit,
      'author': instance.author,
    };

_GithubCommitInfoDto _$GithubCommitInfoDtoFromJson(Map<String, dynamic> json) =>
    _GithubCommitInfoDto(
      message: json['message'] == null ? '' : _asString(json['message']),
      author: json['author'] == null
          ? null
          : GithubCommitAuthorDto.fromJson(
              json['author'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$GithubCommitInfoDtoToJson(
  _GithubCommitInfoDto instance,
) => <String, dynamic>{'message': instance.message, 'author': instance.author};

_GithubCommitAuthorDto _$GithubCommitAuthorDtoFromJson(
  Map<String, dynamic> json,
) => _GithubCommitAuthorDto(
  name: json['name'] == null ? '' : _asString(json['name']),
  date: json['date'] == null ? '' : _asString(json['date']),
);

Map<String, dynamic> _$GithubCommitAuthorDtoToJson(
  _GithubCommitAuthorDto instance,
) => <String, dynamic>{'name': instance.name, 'date': instance.date};

_GithubCommitUserDto _$GithubCommitUserDtoFromJson(Map<String, dynamic> json) =>
    _GithubCommitUserDto(
      login: json['login'] == null ? '' : _asString(json['login']),
      avatarUrl: json['avatar_url'] == null
          ? ''
          : _asString(json['avatar_url']),
    );

Map<String, dynamic> _$GithubCommitUserDtoToJson(
  _GithubCommitUserDto instance,
) => <String, dynamic>{
  'login': instance.login,
  'avatar_url': instance.avatarUrl,
};
