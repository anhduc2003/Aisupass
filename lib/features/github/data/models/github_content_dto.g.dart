// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_content_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GithubContentDto _$GithubContentDtoFromJson(Map<String, dynamic> json) =>
    _GithubContentDto(
      name: json['name'] == null ? '' : _asString(json['name']),
      path: json['path'] == null ? '' : _asString(json['path']),
      sha: json['sha'] == null ? '' : _asString(json['sha']),
      size: json['size'] == null ? 0 : _asInt(json['size']),
      type: json['type'] == null ? '' : _asString(json['type']),
      content: json['content'] as String?,
      encoding: json['encoding'] == null ? '' : _asString(json['encoding']),
      htmlUrl: json['html_url'] == null ? '' : _asString(json['html_url']),
      downloadUrl: json['download_url'] as String?,
    );

Map<String, dynamic> _$GithubContentDtoToJson(_GithubContentDto instance) =>
    <String, dynamic>{
      'name': instance.name,
      'path': instance.path,
      'sha': instance.sha,
      'size': instance.size,
      'type': instance.type,
      'content': instance.content,
      'encoding': instance.encoding,
      'html_url': instance.htmlUrl,
      'download_url': instance.downloadUrl,
    };
