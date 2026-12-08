import 'dart:convert';
import 'dart:typed_data';

import 'package:Aisupass/features/github/data/datasources/github_api_datasource.dart';
import 'package:Aisupass/features/github/domain/models/github_chat_repo.dart';
import 'package:Aisupass/features/github/presentation/providers/github_chat_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

typedef _Handler = ResponseBody Function(RequestOptions options);

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final _Handler handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => handler(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: <String, List<String>>{
    Headers.contentTypeHeader: <String>[Headers.jsonContentType],
  },
);

Map<String, dynamic> _repoJson() => <String, dynamic>{
  'id': 1,
  'name': 'aisupass',
  'full_name': 'dugongzi/aisupass',
  'owner': <String, dynamic>{'login': 'dugongzi'},
  'description': '',
  'private': false,
  'fork': false,
  'archived': false,
  'default_branch': 'master',
  'language': 'Dart',
  'stargazers_count': 0,
  'forks_count': 0,
  'open_issues_count': 0,
  'size': 1,
  'html_url': 'https://github.com/dugongzi/aisupass',
  'clone_url': 'https://github.com/dugongzi/aisupass.git',
  'ssh_url': 'git@github.com:dugongzi/aisupass.git',
  'homepage': '',
  'updated_at': '2026-12-01T10:00:00Z',
  'pushed_at': '2026-12-02T10:00:00Z',
  'permissions': <String, dynamic>{'admin': true, 'push': true, 'pull': true},
};

GithubApiDatasource _api(_FakeAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.github.com'))
    ..httpClientAdapter = adapter;
  return GithubApiDatasource(dio: dio, token: 'test-token');
}

void main() {
  group('GithubChatRepo', () {
    test('parses owner/name and GitHub URLs', () {
      expect(GithubChatRepo.parse('a/b')?.fullName, 'a/b');
      expect(
        GithubChatRepo.parse('https://github.com/a/b.git')?.fullName,
        'a/b',
      );
      expect(GithubChatRepo.parse('no-slash'), isNull);
      expect(GithubChatRepo.parse(''), isNull);
    });

    test('round-trips through JSON and rejects malformed values', () {
      const GithubChatRepo repo = GithubChatRepo(
        fullName: 'a/b',
        defaultBranch: 'dev',
        isPrivate: true,
      );
      final GithubChatRepo? restored = GithubChatRepo.fromJson(repo.toJson());
      expect(restored?.fullName, 'a/b');
      expect(restored?.defaultBranch, 'dev');
      expect(restored?.isPrivate, isTrue);
      expect(GithubChatRepo.fromJson(<String, Object?>{'x': 1}), isNull);
    });
  });

  group('GithubApiDatasource chat endpoints', () {
    test(
      'tree, branch and pull request use the documented REST paths',
      () async {
        late RequestOptions last;
        final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) {
          last = options;
          if (options.path.contains('/git/trees/')) {
            return _json(<String, dynamic>{
              'tree': <dynamic>[
                <String, dynamic>{'path': 'lib/main.dart'},
                <String, dynamic>{'path': 'README.md'},
              ],
            });
          }
          if (options.path.contains('/git/ref/heads/')) {
            return _json(<String, dynamic>{
              'object': <String, dynamic>{'sha': 'head-sha'},
            });
          }
          if (options.path.endsWith('/pulls')) {
            return _json(<String, dynamic>{
              'html_url': 'https://github.com/dugongzi/aisupass/pull/7',
            });
          }
          if (options.method == 'POST') {
            return _json(<String, dynamic>{'ref': 'refs/heads/feature/x'});
          }
          return _json(_repoJson());
        });
        final GithubApiDatasource api = _api(adapter);

        final List<String> paths = await api.fetchTree(
          fullName: 'dugongzi/aisupass',
        );
        expect(paths, <String>['lib/main.dart', 'README.md']);

        await api.createBranch(
          fullName: 'dugongzi/aisupass',
          branch: 'feature/x',
        );
        expect(last.path, '/repos/dugongzi/aisupass/git/refs');
        expect(last.data, <String, dynamic>{
          'ref': 'refs/heads/feature/x',
          'sha': 'head-sha',
        });

        final String url = await api.createPullRequest(
          fullName: 'dugongzi/aisupass',
          title: 'AI edit',
          head: 'feature/x',
        );
        expect(last.path, '/repos/dugongzi/aisupass/pulls');
        expect(last.data['base'], 'master');
        expect(url, 'https://github.com/dugongzi/aisupass/pull/7');
      },
    );

    test('an existing branch is treated as success', () async {
      final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) {
        if (options.path.contains('/git/ref/heads/')) {
          return _json(<String, dynamic>{
            'object': <String, dynamic>{'sha': 'head-sha'},
          });
        }
        if (options.method == 'GET') return _json(_repoJson());
        return _json(<String, dynamic>{
          'message': 'Reference already exists',
        }, status: 422);
      });
      await _api(adapter)
          .createBranch(fullName: 'dugongzi/aisupass', branch: 'feature/x');
    });
  });

  test('the selected chat repo persists across containers', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();

    final ProviderContainer first = ProviderContainer();
    addTearDown(first.dispose);
    expect(await first.read(githubChatRepoSelectionProvider.future), isNull);

    await first
        .read(githubChatRepoSelectionProvider.notifier)
        .select(
          const GithubChatRepo(
            fullName: 'dugongzi/aisupass',
            defaultBranch: 'master',
          ),
        );
    expect(
      first.read(githubChatRepoSelectionProvider).value?.fullName,
      'dugongzi/aisupass',
    );

    final ProviderContainer second = ProviderContainer();
    addTearDown(second.dispose);
    final GithubChatRepo? restored = await second.read(
      githubChatRepoSelectionProvider.future,
    );
    expect(restored?.fullName, 'dugongzi/aisupass');
    expect(restored?.defaultBranch, 'master');
  });
}
