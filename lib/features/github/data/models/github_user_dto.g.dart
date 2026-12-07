// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_user_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GithubUserDto _$GithubUserDtoFromJson(
  Map<String, dynamic> json,
) => _GithubUserDto(
  login: json['login'] == null ? '' : _asString(json['login']),
  name: json['name'] == null ? '' : _asString(json['name']),
  avatarUrl: json['avatar_url'] == null ? '' : _asString(json['avatar_url']),
  htmlUrl: json['html_url'] == null ? '' : _asString(json['html_url']),
  publicRepos: json['public_repos'] == null ? 0 : _asInt(json['public_repos']),
  privateRepos: json['total_private_repos'] == null
      ? 0
      : _asInt(json['total_private_repos']),
);

Map<String, dynamic> _$GithubUserDtoToJson(_GithubUserDto instance) =>
    <String, dynamic>{
      'login': instance.login,
      'name': instance.name,
      'avatar_url': instance.avatarUrl,
      'html_url': instance.htmlUrl,
      'public_repos': instance.publicRepos,
      'total_private_repos': instance.privateRepos,
    };
