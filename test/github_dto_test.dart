import 'dart:convert';

import 'package:Aisupass/features/github/data/models/github_branch_dto.dart';
import 'package:Aisupass/features/github/data/models/github_commit_dto.dart';
import 'package:Aisupass/features/github/data/models/github_content_dto.dart';
import 'package:Aisupass/features/github/data/models/github_repo_dto.dart';
import 'package:Aisupass/features/github/data/models/github_user_dto.dart';
import 'package:Aisupass/features/github/domain/enums/github_content_type.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GithubUserDto', () {
    test('reads profile and repository counts', () {
      final GithubUserDto dto = GithubUserDto.fromJson(<String, dynamic>{
        'login': 'dugongzi',
        'name': 'Dugong',
        'avatar_url': 'https://avatars.example/u/1',
        'html_url': 'https://github.com/dugongzi',
        'public_repos': 12,
        'total_private_repos': 4,
      });

      final account = dto.toEntity();
      expect(account.login, 'dugongzi');
      expect(account.displayName, 'Dugong');
      expect(account.repositoryCount, 16);
    });

    test('falls back to login when name is missing', () {
      final GithubUserDto dto = GithubUserDto.fromJson(<String, dynamic>{
        'login': 'dugongzi',
        'name': null,
      });

      expect(dto.toEntity().displayName, 'dugongzi');
      expect(dto.toEntity().repositoryCount, 0);
    });
  });

  group('GithubRepoDto', () {
    test('maps repository fields, permissions and dates', () {
      final GithubRepoDto dto = GithubRepoDto.fromJson(_repoJson());

      final GithubRepo repo = dto.toEntity();
      expect(repo.id, 42);
      expect(repo.fullName, 'dugongzi/aisupass');
      expect(repo.owner, 'dugongzi');
      expect(repo.ownerAvatarUrl, 'https://avatars.example/u/1');
      expect(repo.description, 'AI escalation assistant');
      expect(repo.isPrivate, isFalse);
      expect(repo.defaultBranch, 'master');
      expect(repo.language, 'Dart');
      expect(repo.stars, 12);
      expect(repo.forks, 3);
      expect(repo.openIssues, 1);
      expect(repo.sizeKb, 2048);
      expect(repo.canPush, isTrue);
      expect(repo.canAdmin, isTrue);
      expect(repo.canEdit, isTrue);
      expect(repo.canManage, isTrue);
      expect(repo.updatedAt, DateTime.parse('2026-12-01T10:00:00Z').toLocal());
    });

    test('archived repositories are read-only for the app', () {
      final GithubRepoDto dto = GithubRepoDto.fromJson(
        _repoJson()..['archived'] = true,
      );

      final GithubRepo repo = dto.toEntity();
      expect(repo.isArchived, isTrue);
      expect(repo.canEdit, isFalse);
      expect(repo.canManage, isTrue);
    });

    test('missing permissions deny writes instead of assuming access', () {
      final Map<String, dynamic> json = _repoJson()..remove('permissions');

      final GithubRepo repo = GithubRepoDto.fromJson(json).toEntity();
      expect(repo.canPush, isFalse);
      expect(repo.canAdmin, isFalse);
    });

    test('search response keeps total count and items', () {
      final GithubSearchDto dto = GithubSearchDto.fromJson(<String, dynamic>{
        'total_count': 2,
        'items': <Map<String, dynamic>>[_repoJson()],
      });

      expect(dto.totalCount, 2);
      expect(dto.items.single.toEntity().name, 'aisupass');
    });
  });

  group('GithubContentDto', () {
    test('decodes utf8 base64 content into editable text', () {
      final GithubContentDto dto = GithubContentDto.fromJson(<String, dynamic>{
        'name': 'README.md',
        'path': 'README.md',
        'sha': 'abc123',
        'size': 12,
        'type': 'file',
        'encoding': 'base64',
        'content': base64Encode(utf8.encode('hello\nworld\n')),
        'html_url':
            'https://github.com/dugongzi/aisupass/blob/master/README.md',
      });

      final file = dto.toFile();
      expect(file.text, 'hello\nworld\n');
      expect(file.isBinary, isFalse);
      expect(file.isTooLarge, isFalse);
      expect(file.isEditable, isTrue);
      expect(file.isMarkdown, isTrue);
      expect(file.lineCount, 3);
      expect(file.sha, 'abc123');
    });

    test('marks NUL bytes and invalid utf8 as binary', () {
      final GithubContentDto nul = GithubContentDto.fromJson(
        _fileJson(bytes: <int>[104, 0, 105]),
      );
      final GithubContentDto invalid = GithubContentDto.fromJson(
        _fileJson(bytes: <int>[0xFF, 0xFE, 0xFD]),
      );

      expect(nul.toFile().isBinary, isTrue);
      expect(nul.toFile().text, isNull);
      expect(invalid.toFile().isBinary, isTrue);
      expect(invalid.toFile().isEditable, isFalse);
    });

    test('content without base64 encoding is treated as too large', () {
      final GithubContentDto dto = GithubContentDto.fromJson(<String, dynamic>{
        'name': 'big.bin',
        'path': 'big.bin',
        'type': 'file',
        'encoding': 'none',
        'content': null,
      });

      expect(dto.toFile().isTooLarge, isTrue);
      expect(dto.toFile().text, isNull);
      expect(dto.toFile().isEditable, isFalse);
    });

    test('directory entries are not files and sort directories first', () {
      final GithubContentDto dir = GithubContentDto.fromJson(<String, dynamic>{
        'name': 'lib',
        'path': 'lib',
        'type': 'dir',
        'sha': 'dir-sha',
      });
      final GithubContentDto file = GithubContentDto.fromJson(
        _fileJson(name: 'a.txt'),
      );

      expect(dir.contentType, GithubContentType.directory);
      expect(dir.toEntry().isDirectory, isTrue);
      expect(file.toEntry().isDirectory, isFalse);
      expect(dir.toFile().isEditable, isFalse);
      expect(dir.toFile().isBinary, isFalse);
      expect(dir.toFile().isTooLarge, isFalse);
    });
  });

  group('GithubBranchDto', () {
    test('reads protected flag and commit sha', () {
      final GithubBranchDto dto = GithubBranchDto.fromJson(<String, dynamic>{
        'name': 'master',
        'protected': true,
        'commit': <String, dynamic>{'sha': 'deadbeef'},
      });

      final branch = dto.toEntity();
      expect(branch.name, 'master');
      expect(branch.isProtected, isTrue);
      expect(branch.sha, 'deadbeef');
    });
  });

  group('GithubCommitDto', () {
    test('uses the first message line and short sha', () {
      final GithubCommitDto dto = GithubCommitDto.fromJson(<String, dynamic>{
        'sha': '1234567890abcdef',
        'html_url': 'https://github.com/dugongzi/aisupass/commit/1234567',
        'commit': <String, dynamic>{
          'message': 'fix(github): handle conflict\n\nLonger description.',
          'author': <String, dynamic>{
            'name': 'Duc Doan',
            'date': '2026-12-02T08:30:00Z',
          },
        },
        'author': <String, dynamic>{
          'login': 'dugongzi',
          'avatar_url': 'https://avatars.example/u/1',
        },
      });

      final commit = dto.toEntity();
      expect(commit.title, 'fix(github): handle conflict');
      expect(commit.shortSha, '1234567');
      expect(commit.authorName, 'Duc Doan');
      expect(commit.authorLogin, 'dugongzi');
      expect(commit.date, DateTime.parse('2026-12-02T08:30:00Z').toLocal());
    });
  });
}

Map<String, dynamic> _repoJson() => <String, dynamic>{
  'id': 42,
  'name': 'aisupass',
  'full_name': 'dugongzi/aisupass',
  'owner': <String, dynamic>{
    'login': 'dugongzi',
    'avatar_url': 'https://avatars.example/u/1',
  },
  'description': 'AI escalation assistant',
  'private': false,
  'fork': false,
  'archived': false,
  'default_branch': 'master',
  'language': 'Dart',
  'stargazers_count': 12,
  'forks_count': 3,
  'open_issues_count': 1,
  'size': 2048,
  'html_url': 'https://github.com/dugongzi/aisupass',
  'clone_url': 'https://github.com/dugongzi/aisupass.git',
  'ssh_url': 'git@github.com:dugongzi/aisupass.git',
  'homepage': '',
  'updated_at': '2026-12-01T10:00:00Z',
  'pushed_at': '2026-12-02T10:00:00Z',
  'permissions': <String, dynamic>{'admin': true, 'push': true, 'pull': true},
};

Map<String, dynamic> _fileJson({String name = 'a.bin', List<int>? bytes}) =>
    <String, dynamic>{
      'name': name,
      'path': name,
      'sha': 'sha-$name',
      'size': bytes?.length ?? 3,
      'type': 'file',
      'encoding': 'base64',
      'content': base64Encode(bytes ?? <int>[1, 2, 3]),
      'html_url': 'https://github.com/dugongzi/aisupass/blob/master/$name',
    };
