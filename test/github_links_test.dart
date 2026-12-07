import 'package:Aisupass/features/github/presentation/utils/github_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? resolve(
    String href, {
    String sourcePath = 'README.md',
    String branch = 'master',
  }) => GithubLinks.resolveMarkdownLink(
    href: href,
    fullName: 'dugongzi/aisupass',
    branch: branch,
    sourcePath: sourcePath,
  );

  test('resolves relative links against the source file directory', () {
    expect(
      resolve('LICENSE'),
      'https://github.com/dugongzi/aisupass/blob/master/LICENSE',
    );
    expect(
      resolve('docs/guide.md'),
      'https://github.com/dugongzi/aisupass/blob/master/docs/guide.md',
    );
    expect(
      resolve('./docs/guide.md'),
      'https://github.com/dugongzi/aisupass/blob/master/docs/guide.md',
    );
    expect(
      resolve('../LICENSE', sourcePath: 'docs/README.md'),
      'https://github.com/dugongzi/aisupass/blob/master/LICENSE',
    );
    expect(
      resolve('/CONTRIBUTING.md'),
      'https://github.com/dugongzi/aisupass/blob/master/CONTRIBUTING.md',
    );
  });

  test('keeps absolute links and encodes branch and path segments', () {
    expect(resolve('https://flutter.dev'), 'https://flutter.dev');
    expect(resolve('mailto:dev@example.com'), 'mailto:dev@example.com');
    expect(
      resolve('guide.md', branch: 'feat/docs'),
      'https://github.com/dugongzi/aisupass/blob/feat%2Fdocs/guide.md',
    );
    expect(
      resolve('my%20doc.md'),
      'https://github.com/dugongzi/aisupass/blob/master/my%20doc.md',
    );
    expect(
      resolve('guide.md#setup'),
      'https://github.com/dugongzi/aisupass/blob/master/guide.md#setup',
    );
  });

  test('drops anchors and paths escaping the repository root', () {
    expect(resolve('#install'), isNull);
    expect(resolve(''), isNull);
    expect(resolve('../../../etc/passwd', sourcePath: 'a/b/README.md'), isNull);
  });
}
