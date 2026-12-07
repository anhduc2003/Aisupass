import 'dart:convert';
import 'dart:typed_data';

import 'package:Aisupass/features/github/data/datasources/github_api_datasource.dart';
import 'package:Aisupass/features/github/domain/enums/github_repo_sort.dart';
import 'package:Aisupass/features/github/domain/enums/github_visibility.dart';
import 'package:Aisupass/features/github/domain/models/github_file_change.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_draft.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_page.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'account, repository and README reads decode the response body',
    () async {
      final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) {
        if (options.path == '/user') {
          return _json(<String, dynamic>{
            'login': 'dugongzi',
            'name': 'Duc Doan',
            'public_repos': 3,
            'total_private_repos': 2,
          });
        }
        if (options.path.endsWith('/readme')) {
          return _json(<String, dynamic>{
            'name': 'README.md',
            'path': 'README.md',
            'sha': 'readme-sha',
            'type': 'file',
            'encoding': 'base64',
            'content': base64Encode(utf8.encode('# AISUPASS')),
          });
        }
        return _json(_repoJson(name: 'aisupass'));
      });
      final GithubApiDatasource api = _api(adapter);

      final account = await api.fetchAccount();
      final repo = await api.fetchRepo('dugongzi/aisupass');
      final readme = await api.fetchReadme(
        fullName: 'dugongzi/aisupass',
        branch: 'master',
      );

      expect(account.login, 'dugongzi');
      expect(account.repositoryCount, 5);
      expect(repo.fullName, 'dugongzi/aisupass');
      expect(repo.defaultBranch, 'master');
      expect(readme.text, '# AISUPASS');
    },
  );

  test(
    'repository listing sends filters and reads the next page marker',
    () async {
      late RequestOptions sent;
      final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) {
        sent = options;
        return _json(
          <Map<String, dynamic>>[_repoJson(name: 'aisupass')],
          headers: <String, List<String>>{
            'link': <String>[
              '<https://api.github.com/user/repos?page=3>; rel="next"',
            ],
          },
        );
      });
      final GithubApiDatasource api = _api(adapter);

      final GithubRepoPage page = await api.fetchRepos(
        page: 2,
        perPage: 30,
        visibility: GithubVisibility.private,
        sort: GithubRepoSort.fullName,
      );

      expect(
        sent.uri.queryParameters,
        containsPair('affiliation', 'owner,collaborator,organization_member'),
      );
      expect(sent.uri.queryParameters['visibility'], 'private');
      expect(sent.uri.queryParameters['sort'], 'full_name');
      expect(sent.uri.queryParameters['direction'], 'asc');
      expect(sent.uri.queryParameters['page'], '2');
      expect(page.items.single.name, 'aisupass');
      expect(page.hasMore, isTrue);
      expect(sent.headers['Authorization'], 'Bearer test-token');
    },
  );

  test('file lookup encodes the path and sends the branch as ref', () async {
    late RequestOptions sent;
    final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) {
      sent = options;
      return _json(<String, dynamic>{
        'name': 'a b.md',
        'path': 'docs/a b.md',
        'sha': 'sha1',
        'type': 'file',
        'encoding': 'base64',
        'content': base64Encode(utf8.encode('# Hi\n')),
      });
    });
    final GithubApiDatasource api = _api(adapter);

    final file = await api.fetchFile(
      fullName: 'dugongzi/aisupass',
      path: 'docs/a b.md',
      branch: 'feature/github',
    );

    expect(sent.uri.toString(), contains('docs/a%20b.md'));
    expect(sent.uri.queryParameters['ref'], 'feature/github');
    expect(file.text, '# Hi\n');
  });

  test('committing a file sends base64 content, sha and branch', () async {
    late RequestOptions sent;
    final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) {
      sent = options;
      return _json(<String, dynamic>{
        'content': <String, dynamic>{'path': 'README.md', 'sha': 'new-sha'},
        'commit': <String, dynamic>{
          'sha': 'commit-sha',
          'html_url': 'https://github.com/dugongzi/aisupass/commit/commit-sha',
          'message': 'Update README.md',
        },
      });
    });
    final GithubApiDatasource api = _api(adapter);

    final commit = await api.saveFile(
      const GithubFileChange(
        fullName: 'dugongzi/aisupass',
        path: 'README.md',
        branch: 'master',
        content: 'Xin chào\n',
        message: 'Update README.md',
        sha: 'old-sha',
      ),
    );

    final Map<String, dynamic> body = sent.data as Map<String, dynamic>;
    final String decoded = utf8.decode(
      base64.decode(body['content'] as String),
    );
    expect(decoded, 'Xin chào\n');
    expect(body['message'], 'Update README.md');
    expect(body['sha'], 'old-sha');
    expect(body['branch'], 'master');
    expect(commit.sha, 'commit-sha');
    expect(commit.shortSha, 'commit-');
  });

  test('search sends visibility qualifier and updated sort', () async {
    late RequestOptions sent;
    final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) {
      sent = options;
      return _json(<String, dynamic>{'total_count': 0, 'items': <dynamic>[]});
    });
    final GithubApiDatasource api = _api(adapter);

    await api.searchRepos(
      query: 'dart',
      owner: 'dugongzi',
      visibility: GithubVisibility.private,
      page: 1,
      perPage: 30,
    );

    expect(sent.uri.queryParameters['q'], 'dart user:dugongzi is:private');
    expect(sent.uri.queryParameters['sort'], 'updated');
  });

  test('branch listing aggregates pages until a short page arrives', () async {
    int requests = 0;
    final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) {
      requests += 1;
      final int page = int.parse(options.uri.queryParameters['page']!);
      expect(options.uri.queryParameters['per_page'], '100');
      if (page == 1) {
        return _json(<Map<String, dynamic>>[
          for (int i = 0; i < 100; i += 1)
            <String, dynamic>{
              'name': 'branch-$i',
              'commit': <String, dynamic>{'sha': 'sha-$i'},
            },
        ]);
      }
      return _json(<Map<String, dynamic>>[
        <String, dynamic>{
          'name': 'last-branch',
          'commit': <String, dynamic>{'sha': 'last-sha'},
        },
      ]);
    });
    final GithubApiDatasource api = _api(adapter);

    final branches = await api.fetchBranches('dugongzi/aisupass');

    expect(requests, 2);
    expect(branches, hasLength(101));
    expect(branches.last.name, 'last-branch');
    expect(branches.last.sha, 'last-sha');
  });

  test('creating a repository posts the form and maps the response', () async {
    late RequestOptions sent;
    final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) {
      sent = options;
      return _json(_repoJson(name: 'new-repo'));
    });
    final GithubApiDatasource api = _api(adapter);

    final repo = await api.createRepo(
      const GithubRepoDraft(
        name: 'new-repo',
        description: 'fresh',
        isPrivate: true,
        autoInit: false,
      ),
    );

    expect(sent.method, 'POST');
    expect(sent.path, '/user/repos');
    final Map<String, dynamic> body = sent.data as Map<String, dynamic>;
    expect(body['name'], 'new-repo');
    expect(body['description'], 'fresh');
    expect(body['private'], isTrue);
    expect(body['auto_init'], isFalse);
    expect(repo.name, 'new-repo');
  });

  test('deleting a file sends the sha in the delete body', () async {
    late RequestOptions sent;
    final _FakeAdapter adapter = _FakeAdapter((RequestOptions options) {
      sent = options;
      return _json(<String, dynamic>{
        'commit': <String, dynamic>{'sha': 'delete-sha'},
      });
    });
    final GithubApiDatasource api = _api(adapter);

    final commit = await api.deleteFile(
      const GithubFileDeletion(
        fullName: 'dugongzi/aisupass',
        path: 'old.txt',
        branch: 'master',
        sha: 'file-sha',
        message: 'Delete old.txt',
      ),
    );

    expect(sent.method, 'DELETE');
    final Map<String, dynamic> body = sent.data as Map<String, dynamic>;
    expect(body['sha'], 'file-sha');
    expect(body['message'], 'Delete old.txt');
    expect(body['branch'], 'master');
    expect(commit.sha, 'delete-sha');
  });
}

GithubApiDatasource _api(_FakeAdapter adapter) {
  final Dio dio = Dio(BaseOptions(baseUrl: 'https://api.github.com'));
  dio.httpClientAdapter = adapter;
  return GithubApiDatasource(dio: dio, token: 'test-token');
}

typedef _Handler = ResponseBody Function(RequestOptions options);

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final _Handler handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.data is Map<String, dynamic>) {
      // Dio 把请求体以 JSON 流交给适配器；这里保留 Map 供测试断言。
      options.extra['requestBody'] = options.data;
    }
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object body, {Map<String, List<String>>? headers}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        ...?headers,
      },
    );

Map<String, dynamic> _repoJson({String name = 'aisupass'}) => <String, dynamic>{
  'id': 1,
  'name': name,
  'full_name': 'dugongzi/$name',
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
  'html_url': 'https://github.com/dugongzi/$name',
  'clone_url': 'https://github.com/dugongzi/$name.git',
  'ssh_url': 'git@github.com:dugongzi/$name.git',
  'homepage': '',
  'updated_at': '2026-12-01T10:00:00Z',
  'pushed_at': '2026-12-02T10:00:00Z',
  'permissions': <String, dynamic>{'admin': true, 'push': true, 'pull': true},
};
