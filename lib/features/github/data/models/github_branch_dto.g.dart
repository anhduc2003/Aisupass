// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_branch_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GithubBranchDto _$GithubBranchDtoFromJson(
  Map<String, dynamic> json,
) => _GithubBranchDto(
  name: json['name'] == null ? '' : _asString(json['name']),
  isProtected: json['protected'] == null ? false : _asBool(json['protected']),
  commit: json['commit'] == null
      ? null
      : GithubBranchCommitDto.fromJson(json['commit'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GithubBranchDtoToJson(_GithubBranchDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'protected': instance.isProtected,
      'commit': instance.commit,
    };

_GithubBranchCommitDto _$GithubBranchCommitDtoFromJson(
  Map<String, dynamic> json,
) => _GithubBranchCommitDto(
  sha: json['sha'] == null ? '' : _asString(json['sha']),
);

Map<String, dynamic> _$GithubBranchCommitDtoToJson(
  _GithubBranchCommitDto instance,
) => <String, dynamic>{'sha': instance.sha};
