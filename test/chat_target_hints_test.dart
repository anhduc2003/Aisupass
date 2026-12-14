import 'package:Aisupass/features/chat/domain/chat_target_hints.dart';
import 'package:Aisupass/features/github/domain/models/github_chat_repo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('repoHintFromMessage', () {
    test('reads a GitHub URL and ignores its trailing path', () {
      expect(
        repoHintFromMessage(
          'xem https://github.com/dugongzi/aisupass/issues/6 giúp tôi',
        )?.fullName,
        'dugongzi/aisupass',
      );
    });

    test('reads labelled and backticked owner/name', () {
      expect(
        repoHintFromMessage('repo: dugongzi/aisupass')?.fullName,
        'dugongzi/aisupass',
      );
      expect(
        repoHintFromMessage('làm trong `dugongzi/aisupass`')?.fullName,
        'dugongzi/aisupass',
      );
      expect(
        repoHintFromMessage('dugongzi/aisupass')?.fullName,
        'dugongzi/aisupass',
      );
    });

    test(
      'does not mistake a repository path or GitHub fixed page for a repo',
      () {
        expect(repoHintFromMessage('lib/features/chat'), isNull);
        expect(repoHintFromMessage('lib/main.dart'), isNull);
        expect(
          repoHintFromMessage('https://github.com/features/copilot'),
          isNull,
        );
        expect(repoHintFromMessage('làm thế nào để build?'), isNull);
      },
    );

    test('returns a parseable repo object', () {
      final GithubChatRepo? repo = repoHintFromMessage(
        'github.com/dugongzi/aisupass',
      );
      expect(repo, isA<GithubChatRepo>());
      expect(repo?.owner, 'dugongzi');
      expect(repo?.name, 'aisupass');
    });
  });

  group('androidPackageFromMessage', () {
    test('reads an explicit package or app target', () {
      expect(androidPackageFromMessage('com.example.game'), 'com.example.game');
      expect(
        androidPackageFromMessage(
          'phân tích package: com.example.game giúp tôi',
        ),
        'com.example.game',
      );
      expect(
        androidPackageFromMessage('dump app `com.example.game`'),
        'com.example.game',
      );
      expect(
        androidPackageFromMessage('ứng dụng: vn.example.app'),
        'vn.example.app',
      );
    });

    test('does not mistake domains or paths for package names', () {
      expect(androidPackageFromMessage('flutter.dev'), isNull);
      expect(androidPackageFromMessage('lib/features/chat'), isNull);
      expect(androidPackageFromMessage('com/example/game'), isNull);
    });
  });
}
