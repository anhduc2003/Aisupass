// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_repo_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GithubRepoDto _$GithubRepoDtoFromJson(Map<String, dynamic> json) =>
    _GithubRepoDto(
      id: json['id'] == null ? 0 : _asInt(json['id']),
      name: json['name'] == null ? '' : _asString(json['name']),
      fullName: json['full_name'] == null ? '' : _asString(json['full_name']),
      description: json['description'] == null
          ? ''
          : _asString(json['description']),
      private: json['private'] == null ? false : _asBool(json['private']),
      fork: json['fork'] == null ? false : _asBool(json['fork']),
      archived: json['archived'] == null ? false : _asBool(json['archived']),
      defaultBranch: json['default_branch'] == null
          ? ''
          : _asString(json['default_branch']),
      language: json['language'] == null ? '' : _asString(json['language']),
      stars: json['stargazers_count'] == null
          ? 0
          : _asInt(json['stargazers_count']),
      forks: json['forks_count'] == null ? 0 : _asInt(json['forks_count']),
      openIssues: json['open_issues_count'] == null
          ? 0
          : _asInt(json['open_issues_count']),
      size: json['size'] == null ? 0 : _asInt(json['size']),
      htmlUrl: json['html_url'] == null ? '' : _asString(json['html_url']),
      cloneUrl: json['clone_url'] == null ? '' : _asString(json['clone_url']),
      sshUrl: json['ssh_url'] == null ? '' : _asString(json['ssh_url']),
      homepage: json['homepage'] == null ? '' : _asString(json['homepage']),
      updatedAt: json['updated_at'] as String?,
      pushedAt: json['pushed_at'] as String?,
      owner: json['owner'] == null
          ? null
          : GithubRepoOwnerDto.fromJson(json['owner'] as Map<String, dynamic>),
      permissions: json['permissions'] == null
          ? null
          : GithubPermissionsDto.fromJson(
              json['permissions'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$GithubRepoDtoToJson(_GithubRepoDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'full_name': instance.fullName,
      'description': instance.description,
      'private': instance.private,
      'fork': instance.fork,
      'archived': instance.archived,
      'default_branch': instance.defaultBranch,
      'language': instance.language,
      'stargazers_count': instance.stars,
      'forks_count': instance.forks,
      'open_issues_count': instance.openIssues,
      'size': instance.size,
      'html_url': instance.htmlUrl,
      'clone_url': instance.cloneUrl,
      'ssh_url': instance.sshUrl,
      'homepage': instance.homepage,
      'updated_at': instance.updatedAt,
      'pushed_at': instance.pushedAt,
      'owner': instance.owner,
      'permissions': instance.permissions,
    };

_GithubRepoOwnerDto _$GithubRepoOwnerDtoFromJson(Map<String, dynamic> json) =>
    _GithubRepoOwnerDto(
      login: json['login'] == null ? '' : _asString(json['login']),
      avatarUrl: json['avatar_url'] == null
          ? ''
          : _asString(json['avatar_url']),
    );

Map<String, dynamic> _$GithubRepoOwnerDtoToJson(_GithubRepoOwnerDto instance) =>
    <String, dynamic>{
      'login': instance.login,
      'avatar_url': instance.avatarUrl,
    };

_GithubPermissionsDto _$GithubPermissionsDtoFromJson(
  Map<String, dynamic> json,
) => _GithubPermissionsDto(
  admin: json['admin'] == null ? false : _asBool(json['admin']),
  push: json['push'] == null ? false : _asBool(json['push']),
  pull: json['pull'] == null ? false : _asBool(json['pull']),
);

Map<String, dynamic> _$GithubPermissionsDtoToJson(
  _GithubPermissionsDto instance,
) => <String, dynamic>{
  'admin': instance.admin,
  'push': instance.push,
  'pull': instance.pull,
};

_GithubSearchDto _$GithubSearchDtoFromJson(Map<String, dynamic> json) =>
    _GithubSearchDto(
      totalCount: json['total_count'] == null ? 0 : _asInt(json['total_count']),
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => GithubRepoDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <GithubRepoDto>[],
    );

Map<String, dynamic> _$GithubSearchDtoToJson(_GithubSearchDto instance) =>
    <String, dynamic>{
      'total_count': instance.totalCount,
      'items': instance.items,
    };
