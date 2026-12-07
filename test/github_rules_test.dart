import 'package:Aisupass/features/github/domain/utils/github_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isValidGithubRepoName', () {
    test('accepts common repository names', () {
      for (final String name in <String>[
        'aisupass',
        'my-project',
        'my_project',
        'project.v2',
        'A1',
      ]) {
        expect(isValidGithubRepoName(name), isTrue, reason: name);
      }
    });

    test('rejects empty, long and unsafe names', () {
      expect(isValidGithubRepoName(''), isFalse);
      expect(isValidGithubRepoName('   '), isFalse);
      expect(isValidGithubRepoName('a' * 101), isFalse);
      expect(isValidGithubRepoName('.hidden'), isFalse);
      expect(isValidGithubRepoName('-leading'), isFalse);
      expect(isValidGithubRepoName('has space'), isFalse);
      expect(isValidGithubRepoName('slash/name'), isFalse);
      expect(isValidGithubRepoName('..'), isFalse);
    });

    test('trims surrounding whitespace before validating', () {
      expect(isValidGithubRepoName('  aisupass  '), isTrue);
    });
  });

  group('isValidGithubFilePath', () {
    test('accepts relative nested paths', () {
      expect(isValidGithubFilePath('README.md'), isTrue);
      expect(isValidGithubFilePath('lib/features/github/page.dart'), isTrue);
      expect(isValidGithubFilePath('docs/a b.md'), isTrue);
    });

    test('rejects absolute, empty and traversal paths', () {
      expect(isValidGithubFilePath(''), isFalse);
      expect(isValidGithubFilePath('/etc/passwd'), isFalse);
      expect(isValidGithubFilePath('lib/'), isFalse);
      expect(isValidGithubFilePath('lib//page.dart'), isFalse);
      expect(isValidGithubFilePath('lib/../page.dart'), isFalse);
      expect(isValidGithubFilePath('./page.dart'), isFalse);
    });
  });

  test('normalizeGithubFilePath strips leading and trailing slashes', () {
    expect(normalizeGithubFilePath(' /docs/readme.md/ '), 'docs/readme.md');
  });
}
