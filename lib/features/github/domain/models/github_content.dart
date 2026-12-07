import 'package:Aisupass/features/github/domain/enums/github_content_type.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'github_content.freezed.dart';

/// 目录里的一个条目（文件、目录、子模块或符号链接）。
@freezed
abstract class GithubContentEntry with _$GithubContentEntry {
  const GithubContentEntry._();

  const factory GithubContentEntry({
    required String name,
    required String path,
    @Default('') String sha,
    @Default(0) int size,
    @Default(GithubContentType.unknown) GithubContentType type,
    @Default('') String htmlUrl,
    @Default('') String downloadUrl,
  }) = _GithubContentEntry;

  bool get isDirectory => type.isDirectory;
}

/// 一个目录的文件列表。
@freezed
abstract class GithubDirectory with _$GithubDirectory {
  const GithubDirectory._();

  const factory GithubDirectory({
    @Default('') String path,
    @Default('') String branch,
    @Default(<GithubContentEntry>[]) List<GithubContentEntry> entries,
  }) = _GithubDirectory;

  /// 目录优先、同类按名称排序，与 GitHub 网页的浏览顺序一致。
  List<GithubContentEntry> get sortedEntries {
    final List<GithubContentEntry> sorted = <GithubContentEntry>[...entries];
    sorted.sort((GithubContentEntry a, GithubContentEntry b) {
      if (a.isDirectory != b.isDirectory) return a.isDirectory ? -1 : 1;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return sorted;
  }
}

/// 单个文件的内容与可编辑性。
///
/// [text] 为 null 表示没有可编辑文本：二进制、超过 Contents API 上限，
/// 或者根本不是普通文件（符号链接、子模块）。
@freezed
abstract class GithubFile with _$GithubFile {
  const GithubFile._();

  const factory GithubFile({
    required String path,
    @Default('') String name,
    @Default('') String sha,
    @Default(0) int size,
    String? text,
    @Default(false) bool isBinary,
    @Default(false) bool isTooLarge,
    @Default('') String htmlUrl,
    @Default('') String downloadUrl,
  }) = _GithubFile;

  /// 能否在 app 内编辑并提交。
  bool get isEditable => text != null && !isBinary && !isTooLarge;

  /// 文本行数，没有文本时为 0。
  int get lineCount => text == null ? 0 : '\n'.allMatches(text!).length + 1;

  /// 是否像 Markdown，用于决定要不要给预览入口。
  bool get isMarkdown {
    final String lower = path.toLowerCase();
    return lower.endsWith('.md') || lower.endsWith('.markdown');
  }
}
