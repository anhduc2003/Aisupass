import 'package:Aisupass/features/github/domain/utils/github_write_guard.dart';
import 'package:flutter_test/flutter_test.dart';

String _bigFile({int lines = 120, int lineLength = 40}) {
  final String line = 'x' * lineLength;
  return List<String>.filled(lines, line).join('\n');
}

void main() {
  test('flags a truncated read written back as the whole file', () {
    final String oldContent = _bigFile();
    final String newContent = oldContent.substring(0, oldContent.length ~/ 4);
    final String? warning = githubPartialOverwriteWarning(
      oldContent: oldContent,
      newContent: newContent,
    );
    expect(warning, isNotNull);
    expect(warning, contains('truncated read'));
  });

  test('flags a write that drops more than a tenth of the file', () {
    final String oldContent = _bigFile(lines: 120, lineLength: 100);
    final String newContent = oldContent.substring(
      0,
      (oldContent.length * 0.7).round(),
    );
    expect(
      githubPartialOverwriteWarning(
        oldContent: oldContent,
        newContent: newContent,
      ),
      isNotNull,
    );
  });

  test('allows a normal edit that keeps most of the file', () {
    final String oldContent = _bigFile();
    final String newContent =
        '${oldContent.substring(0, oldContent.length - 60)}\nnew line\n';
    expect(
      githubPartialOverwriteWarning(
        oldContent: oldContent,
        newContent: newContent,
      ),
      isNull,
    );
  });

  test('ignores small files', () {
    expect(
      githubPartialOverwriteWarning(oldContent: 'a\nb\nc\n', newContent: 'a\n'),
      isNull,
    );
  });

  test('ignores short files even when they shrink a lot', () {
    final String oldContent = List<String>.filled(10, 'x' * 400).join('\n');
    expect(
      githubPartialOverwriteWarning(oldContent: oldContent, newContent: 'x\n'),
      isNull,
    );
  });

  test('does not flag an empty current file', () {
    expect(
      githubPartialOverwriteWarning(oldContent: '', newContent: 'new'),
      isNull,
    );
  });
}
