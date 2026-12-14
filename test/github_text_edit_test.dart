import 'package:Aisupass/features/github/domain/exceptions/github_exception.dart';
import 'package:Aisupass/features/github/domain/utils/github_text_edit.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('replaces one unique snippet', () {
    const String source = 'class A {\n  fun a() {}\n}\n';
    final String updated = applyGithubTextEdits(source, const <GithubTextEdit>[
      GithubTextEdit(oldText: 'fun a()', newText: 'fun b()'),
    ]);
    expect(updated, 'class A {\n  fun b() {}\n}\n');
  });

  test('applies several non-overlapping edits', () {
    const String source = 'one\ntwo\nthree\n';
    final String updated = applyGithubTextEdits(source, const <GithubTextEdit>[
      GithubTextEdit(oldText: 'one', newText: '1'),
      GithubTextEdit(oldText: 'three', newText: '3'),
    ]);
    expect(updated, '1\ntwo\n3\n');
  });

  test('allows deleting a snippet with an empty replacement', () {
    const String source = 'keep\ndrop\nkeep\n';
    final String updated = applyGithubTextEdits(source, const <GithubTextEdit>[
      GithubTextEdit(oldText: 'drop\n', newText: ''),
    ]);
    expect(updated, 'keep\nkeep\n');
  });

  test('rejects a snippet that is missing', () {
    expect(
      () => applyGithubTextEdits('abc', const <GithubTextEdit>[
        GithubTextEdit(oldText: 'zzz', newText: 'x'),
      ]),
      throwsA(
        isA<GithubException>().having(
          (GithubException e) => e.message,
          'message',
          contains('was not found'),
        ),
      ),
    );
  });

  test('rejects a snippet that matches twice', () {
    expect(
      () => applyGithubTextEdits('x\ny\nx\n', const <GithubTextEdit>[
        GithubTextEdit(oldText: 'x', newText: 'z'),
      ]),
      throwsA(
        isA<GithubException>().having(
          (GithubException e) => e.message,
          'message',
          contains('more than once'),
        ),
      ),
    );
  });

  test('rejects overlapping edits instead of guessing', () {
    expect(
      () => applyGithubTextEdits('abcdef', const <GithubTextEdit>[
        GithubTextEdit(oldText: 'abc', newText: 'x'),
        GithubTextEdit(oldText: 'bcd', newText: 'y'),
      ]),
      throwsA(
        isA<GithubException>().having(
          (GithubException e) => e.message,
          'message',
          contains('overlaps'),
        ),
      ),
    );
  });

  test('rejects an empty edit list', () {
    expect(
      () => applyGithubTextEdits('abc', const <GithubTextEdit>[]),
      throwsA(isA<GithubException>()),
    );
  });
}
