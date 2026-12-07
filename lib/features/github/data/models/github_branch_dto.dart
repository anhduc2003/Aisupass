// ignore_for_file: invalid_annotation_target
import 'package:Aisupass/features/github/domain/models/github_branch.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_branch_dto.freezed.dart';
part 'github_branch_dto.g.dart';

/// `GET /repos/{owner}/{repo}/branches` 的列表项。
@freezed
abstract class GithubBranchDto with _$GithubBranchDto {
  const GithubBranchDto._();

  const factory GithubBranchDto({
    @JsonKey(fromJson: _asString) @Default('') String name,
    @JsonKey(name: 'protected', fromJson: _asBool)
    @Default(false)
    bool isProtected,
    GithubBranchCommitDto? commit,
  }) = _GithubBranchDto;

  factory GithubBranchDto.fromJson(Map<String, dynamic> json) =>
      _$GithubBranchDtoFromJson(json);

  GithubBranch toEntity() => GithubBranch(
    name: name,
    sha: commit?.sha ?? '',
    isProtected: isProtected,
  );
}

/// 分支指向的提交。
@freezed
abstract class GithubBranchCommitDto with _$GithubBranchCommitDto {
  const factory GithubBranchCommitDto({
    @JsonKey(fromJson: _asString) @Default('') String sha,
  }) = _GithubBranchCommitDto;

  factory GithubBranchCommitDto.fromJson(Map<String, dynamic> json) =>
      _$GithubBranchCommitDtoFromJson(json);
}

String _asString(Object? value) => value?.toString().trim() ?? '';

bool _asBool(Object? value) => switch (value) {
  final bool flag => flag,
  final num number => number != 0,
  final String text => text.toLowerCase() == 'true',
  _ => false,
};
