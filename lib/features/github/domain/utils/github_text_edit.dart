import 'package:Aisupass/features/github/domain/enums/github_failure.dart';
import 'package:Aisupass/features/github/domain/exceptions/github_exception.dart';

/// Một phép thay thế nguyên văn trong file.
class GithubTextEdit {
  const GithubTextEdit({required this.oldText, required this.newText});

  /// Đoạn văn bản hiện có, phải khớp đúng một lần.
  final String oldText;

  /// Nội dung thay vào; chuỗi rỗng nghĩa là xoá đoạn đó.
  final String newText;
}

/// Áp dụng nhiều phép thay thế trên [source] tại một thời điểm.
///
/// Mỗi [GithubTextEdit.oldText] phải xuất hiện đúng một lần trong bản gốc;
/// lỗi thay vì đoán vị trí để một lần sửa sai không ghi đè cả file.
String applyGithubTextEdits(String source, List<GithubTextEdit> edits) {
  if (edits.isEmpty) {
    throw const GithubException(
      GithubFailure.validation,
      message: 'edits must contain at least one replacement',
    );
  }

  final List<_EditMatch> matches = <_EditMatch>[];
  for (int i = 0; i < edits.length; i += 1) {
    final GithubTextEdit edit = edits[i];
    if (edit.oldText.isEmpty) {
      throw GithubException(
        GithubFailure.validation,
        message: 'edit ${i + 1}: old must not be empty',
      );
    }
    final int first = source.indexOf(edit.oldText);
    if (first < 0) {
      throw GithubException(
        GithubFailure.validation,
        message:
            'edit ${i + 1}: old text was not found. Copy it verbatim from '
            'github_read_file, including whitespace.',
      );
    }
    final int second = source.indexOf(
      edit.oldText,
      first + edit.oldText.length,
    );
    if (second >= 0) {
      throw GithubException(
        GithubFailure.validation,
        message:
            'edit ${i + 1}: old text matches more than once. Add surrounding '
            'lines so the match is unique.',
      );
    }
    final _EditMatch match = _EditMatch(
      start: first,
      length: edit.oldText.length,
      replacement: edit.newText,
    );
    for (final _EditMatch existing in matches) {
      if (match.start < existing.end && existing.start < match.end) {
        throw GithubException(
          GithubFailure.validation,
          message:
              'edit ${i + 1} overlaps an earlier edit. Keep the replaced '
              'snippets separate.',
        );
      }
    }
    matches.add(match);
  }

  matches.sort((_EditMatch a, _EditMatch b) => a.start.compareTo(b.start));
  final StringBuffer output = StringBuffer();
  int cursor = 0;
  for (final _EditMatch match in matches) {
    output
      ..write(source.substring(cursor, match.start))
      ..write(match.replacement);
    cursor = match.end;
  }
  output.write(source.substring(cursor));
  return output.toString();
}

class _EditMatch {
  const _EditMatch({
    required this.start,
    required this.length,
    required this.replacement,
  });

  final int start;
  final int length;
  final String replacement;

  int get end => start + length;
}
