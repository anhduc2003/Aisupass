// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_write_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GithubWriteResponseDto _$GithubWriteResponseDtoFromJson(
  Map<String, dynamic> json,
) => _GithubWriteResponseDto(
  content: json['content'] == null
      ? null
      : GithubContentDto.fromJson(json['content'] as Map<String, dynamic>),
  commit: json['commit'] == null
      ? null
      : GithubCommitRefDto.fromJson(json['commit'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GithubWriteResponseDtoToJson(
  _GithubWriteResponseDto instance,
) => <String, dynamic>{'content': instance.content, 'commit': instance.commit};

_GithubCommitRefDto _$GithubCommitRefDtoFromJson(Map<String, dynamic> json) =>
    _GithubCommitRefDto(
      sha: json['sha'] == null ? '' : _asString(json['sha']),
      htmlUrl: json['html_url'] == null ? '' : _asString(json['html_url']),
      message: json['message'] == null ? '' : _asString(json['message']),
    );

Map<String, dynamic> _$GithubCommitRefDtoToJson(_GithubCommitRefDto instance) =>
    <String, dynamic>{
      'sha': instance.sha,
      'html_url': instance.htmlUrl,
      'message': instance.message,
    };
