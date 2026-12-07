// ignore_for_file: invalid_annotation_target
import 'package:Aisupass/features/github/domain/enums/github_content_type.dart';
import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:Aisupass/features/github/domain/utils/github_content_decoder.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_content_dto.freezed.dart';
part 'github_content_dto.g.dart';

/// Contents API 的单个条目。
///
/// 目录接口返回数组，文件接口返回对象，两者共用这份结构；
/// 目录项没有 `content` / `encoding`，所以两个字段都可空。
@freezed
abstract class GithubContentDto with _$GithubContentDto {
  const GithubContentDto._();

  const factory GithubContentDto({
    @JsonKey(fromJson: _asString) @Default('') String name,
    @JsonKey(fromJson: _asString) @Default('') String path,
    @JsonKey(fromJson: _asString) @Default('') String sha,
    @JsonKey(fromJson: _asInt) @Default(0) int size,
    @JsonKey(fromJson: _asString) @Default('') String type,
    String? content,
    @JsonKey(fromJson: _asString) @Default('') String encoding,
    @JsonKey(name: 'html_url', fromJson: _asString) @Default('') String htmlUrl,
    @JsonKey(name: 'download_url') String? downloadUrl,
  }) = _GithubContentDto;

  factory GithubContentDto.fromJson(Map<String, dynamic> json) =>
      _$GithubContentDtoFromJson(json);

  GithubContentType get contentType => GithubContentType.fromApi(type);

  GithubContentEntry toEntry() => GithubContentEntry(
    name: name,
    path: path,
    sha: sha,
    size: size,
    type: contentType,
    htmlUrl: htmlUrl,
    downloadUrl: downloadUrl?.trim() ?? '',
  );

  GithubFile toFile() {
    final GithubDecodedContent decoded = decodeGithubContent(
      type: contentType,
      content: content,
      encoding: encoding,
    );
    return GithubFile(
      path: path,
      name: name,
      sha: sha,
      size: size,
      text: decoded.text,
      isBinary: decoded.isBinary,
      isTooLarge: decoded.isTooLarge,
      htmlUrl: htmlUrl,
      downloadUrl: downloadUrl?.trim() ?? '',
    );
  }
}

String _asString(Object? value) => value?.toString().trim() ?? '';

int _asInt(Object? value) => switch (value) {
  final int number => number,
  final num number => number.toInt(),
  final String text => int.tryParse(text) ?? 0,
  _ => 0,
};
