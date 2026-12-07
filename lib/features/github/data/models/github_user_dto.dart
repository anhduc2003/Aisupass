// ignore_for_file: invalid_annotation_target
import 'package:Aisupass/features/github/domain/models/github_account.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_user_dto.freezed.dart';
part 'github_user_dto.g.dart';

/// `GET /user` 的响应。
@freezed
abstract class GithubUserDto with _$GithubUserDto {
  const GithubUserDto._();

  const factory GithubUserDto({
    @JsonKey(fromJson: _asString) @Default('') String login,
    @JsonKey(fromJson: _asString) @Default('') String name,
    @JsonKey(name: 'avatar_url', fromJson: _asString)
    @Default('')
    String avatarUrl,
    @JsonKey(name: 'html_url', fromJson: _asString) @Default('') String htmlUrl,
    @JsonKey(name: 'public_repos', fromJson: _asInt)
    @Default(0)
    int publicRepos,
    @JsonKey(name: 'total_private_repos', fromJson: _asInt)
    @Default(0)
    int privateRepos,
  }) = _GithubUserDto;

  factory GithubUserDto.fromJson(Map<String, dynamic> json) =>
      _$GithubUserDtoFromJson(json);

  GithubAccount toEntity() => GithubAccount(
    login: login,
    name: name,
    avatarUrl: avatarUrl,
    htmlUrl: htmlUrl,
    publicRepos: publicRepos,
    privateRepos: privateRepos,
  );
}

String _asString(Object? value) => value?.toString().trim() ?? '';

int _asInt(Object? value) => switch (value) {
  final int number => number,
  final num number => number.toInt(),
  final String text => int.tryParse(text) ?? 0,
  _ => 0,
};
