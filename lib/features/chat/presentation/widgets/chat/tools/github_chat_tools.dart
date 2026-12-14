import 'dart:convert';

import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/presentation/widgets/chat/tools/tool_schema.dart';
import 'package:Aisupass/features/github/domain/enums/github_failure.dart';
import 'package:Aisupass/features/github/domain/enums/github_repo_sort.dart';
import 'package:Aisupass/features/github/domain/enums/github_visibility.dart';
import 'package:Aisupass/features/github/domain/exceptions/github_exception.dart';
import 'package:Aisupass/features/github/domain/models/github_chat_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:Aisupass/features/github/domain/models/github_file_change.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_page.dart';
import 'package:Aisupass/features/github/domain/repositories/github_repo_repository.dart';
import 'package:Aisupass/features/github/domain/utils/github_read_budget.dart';
import 'package:Aisupass/features/github/domain/utils/github_text_edit.dart';
import 'package:Aisupass/features/github/domain/utils/github_write_guard.dart';
import 'package:Aisupass/features/github/presentation/providers/github_auth_provider.dart';
import 'package:Aisupass/features/github/presentation/providers/github_chat_provider.dart';
import 'package:Aisupass/features/github/presentation/providers/github_repo_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 单次读文件返回的字节窗口；工具结果总预算 16k 字符，留出 JSON 头的空间。
const int _defaultReadBytes = 12000;
const int _maxReadBytes = 13000;
const int _maxReadResultChars = 15000;
const int _maxTreePaths = 400;

/// 没有选中仓库时，这些工具不该出现在模型面前：它们全都要求一个仓库，
/// 放进去只会让模型先去找仓库，而不是先问用户选哪个。
const Set<String> _repoScopedTools = <String>{
  'github_tree',
  'github_read_file',
  'github_write_file',
  'github_edit_file',
  'github_create_branch',
  'github_open_pr',
};

/// GitHub 仓库工具：让对话里的模型直接读、改、提交并开 PR。
///
/// 工具列表跟着输入栏的仓库 chip 走：选中仓库时不提供 `github_list_repos`
/// （避免模型把范围扩大到整个账号）；没选中时只保留状态与列表工具，
/// 读写工具根本不可见（避免模型在没有目标时自己翻仓库）。
///
/// 每个工具也接受 `repo: "owner/name"`，写入返回真实提交 / PR 链接。
List<ChatToolDefinition> githubChatTools(
  Ref ref, {
  required bool hasSelectedRepo,
}) {
  final List<ChatToolDefinition> tools = <ChatToolDefinition>[
  ChatToolDefinition(
    name: 'github_status',
    description:
        'Check GitHub access for this chat: whether a token is configured, '
        'which account it belongs to, and which repository is selected. Call '
        'it before any other github_* tool instead of guessing a repo.',
    parameters: objectSchema(properties: <String, dynamic>{}),
    execute: (Map<String, dynamic> arguments) async {
      final session = await ref.read(githubAuthProvider.future);
      final GithubChatRepo? selected = await ref.read(
        githubChatRepoSelectionProvider.future,
      );
      return jsonEncode(<String, Object?>{
        'configured': session != null,
        if (session != null) 'login': session.account.login,
        'selectedRepo': selected?.fullName,
        'defaultBranch': selected?.defaultBranch,
        'hint': session == null
            ? 'Ask the user to sign in under Settings > GitHub.'
            : selected == null
            ? 'No repository selected. Ask the user to pick one with the repo '
                  'chip (or give owner/name); do not call github_list_repos '
                  'just to choose one.'
            : 'Work on this selected repository. Do not call github_list_repos '
                  'and do not pass another repo unless the user explicitly asks '
                  'to switch.',
      });
    },
  ),
  ChatToolDefinition(
    name: 'github_list_repos',
    description:
        'List repositories the connected GitHub account can access, most '
        'recently updated first. Call it only when the user explicitly asks to '
        'see or browse their repositories; never call it to choose a repo for '
        'a task, and it is not available while a repo is selected.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'query': stringProperty(
          description: 'Optional case-insensitive substring filter.',
        ),
      },
    ),
    execute: (Map<String, dynamic> arguments) async {
      final String query = stringArg(arguments, 'query').toLowerCase();
      final GithubChatRepo? selected = await ref.read(
        githubChatRepoSelectionProvider.future,
      );
      if (selected != null) {
        return jsonEncode(<String, Object?>{
          'error': 'repoSelected',
          'selectedRepo': selected.fullName,
          'next':
              'The chat is scoped to ${selected.fullName}; work there. Do not '
              'list other repositories unless the user unselects this repo and '
              'asks for the list.',
        });
      }
      try {
        final GithubRepoPage page = await ref
            .read(githubRepoRepositoryProvider)
            .fetchRepos(
              page: 1,
              perPage: 100,
              visibility: GithubVisibility.all,
              sort: GithubRepoSort.updated,
            );
        final List<GithubRepo> repos = query.isEmpty
            ? page.items
            : page.items
                  .where(
                    (GithubRepo repo) =>
                        repo.fullName.toLowerCase().contains(query) ||
                        repo.description.toLowerCase().contains(query),
                  )
                  .toList(growable: false);
        return jsonEncode(<String, Object?>{
          'count': repos.length,
          'repos': repos
              .map(
                (GithubRepo repo) => <String, Object?>{
                  'repo': repo.fullName,
                  'defaultBranch': repo.defaultBranch,
                  'private': repo.isPrivate,
                  if (repo.description.isNotEmpty)
                    'description': repo.description,
                },
              )
              .toList(growable: false),
          'next':
              'This is a user-requested listing. Ask the user which repository '
              'to use and let them select it; do not open files in any repo '
              'before they choose.',
        });
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'github_tree',
    description:
        'List file paths in a repository (recursive git tree). Filter with '
        '`prefix` (e.g. "lib/") or `extension` (e.g. ".dart") to keep the '
        'result small. Call it before reading files instead of guessing paths.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'repo': stringProperty(
          description: 'owner/name; defaults to the selected repo.',
        ),
        'ref': stringProperty(
          description: 'Branch, tag or commit; defaults to the default branch.',
        ),
        'prefix': stringProperty(
          description: 'Only paths starting with this prefix.',
        ),
        'extension': stringProperty(
          description: 'Only paths ending with this suffix.',
        ),
      },
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final GithubChatRepo repo = await _resolveRepo(ref, arguments);
        final String prefix = stringArg(arguments, 'prefix');
        final String extension = stringArg(arguments, 'extension');
        final List<String> paths = await _repository(
          ref,
        ).fetchTree(fullName: repo.fullName, ref: stringArg(arguments, 'ref'));
        final List<String> filtered = paths
            .where(
              (String path) =>
                  (prefix.isEmpty || path.startsWith(prefix)) &&
                  (extension.isEmpty || path.endsWith(extension)),
            )
            .toList(growable: false);
        return jsonEncode(<String, Object?>{
          'repo': repo.fullName,
          'total': filtered.length,
          'truncated': filtered.length > _maxTreePaths,
          'paths': filtered.take(_maxTreePaths).toList(growable: false),
        });
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'github_read_file',
    description:
        'Read one text file from a repository, including files larger than '
        '1 MB. Returns a byte window (default 12 KB), its blob sha, size, '
        'offset and nextOffset. When eof is false, call again with '
        'offset=nextOffset to continue; never repeat the same offset. Binary '
        'files return isBinary=true and must not be retried as text.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'repo': stringProperty(
          description: 'owner/name; defaults to the selected repo.',
        ),
        'path': stringProperty(
          description: 'File path inside the repo, e.g. lib/main.dart',
        ),
        'ref': stringProperty(
          description: 'Branch, tag or commit; defaults to the default branch.',
        ),
        'offset': intProperty(
          description: 'Byte offset to start from; defaults to 0.',
          minimum: 0,
        ),
        'limit': intProperty(
          description:
              'Bytes to return (default $_defaultReadBytes, max '
              '$_maxReadBytes). Keep it small for generated or lock files.',
          minimum: 512,
          maximum: _maxReadBytes,
        ),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final GithubChatRepo repo = await _resolveRepo(ref, arguments);
        final int offset = intArg(arguments, 'offset', fallback: 0) ?? 0;
        final int limit =
            (intArg(arguments, 'limit', fallback: _defaultReadBytes) ??
                    _defaultReadBytes)
                .clamp(512, _maxReadBytes);
        final GithubFileSlice slice = await _repository(ref).fetchFileSlice(
          fullName: repo.fullName,
          path: requireString(arguments, 'path'),
          branch: _branchOf(repo, arguments),
          offset: offset,
          maxBytes: limit,
        );
        final bool hasMore = !slice.eof && !slice.isBinary;
        final Map<String, Object?> payload = <String, Object?>{
          'repo': repo.fullName,
          'path': slice.path,
          'sha': slice.sha,
          'size': slice.size,
          'offset': slice.offset,
          'nextOffset': slice.nextOffset,
          'eof': slice.eof,
          'isBinary': slice.isBinary,
          if (slice.downloadUrl.isNotEmpty) 'downloadUrl': slice.downloadUrl,
          if (slice.text != null) 'content': slice.text,
          'next': slice.isBinary
              ? 'This is a binary file. Use downloadUrl or the GitHub page; do '
                    'not retry it as text.'
              : hasMore
              ? 'Call github_read_file with offset=${slice.nextOffset} to read '
                    'the next window; do not repeat the same offset.'
              : 'End of file.',
        };
        String result = jsonEncode(payload);
        final String? content = slice.text;
        // 换行、引号和控制字符会让 JSON 比原始字节更长；超预算时按「编码后
        // 的长度」二分出能放下的最长前缀，保证 offset 一定前进，不会返回空
        // 窗口让模型死循环。
        if (content != null &&
            content.isNotEmpty &&
            result.length > _maxReadResultChars) {
          final String trimmed = content.substring(
            0,
            fittingGithubReadContentPrefix(
              payload: payload,
              content: content,
              maxChars: _maxReadResultChars,
            ),
          );
          final int nextOffset = slice.offset + utf8.encode(trimmed).length;
          payload['content'] = trimmed;
          payload['nextOffset'] = nextOffset;
          payload['eof'] = nextOffset >= slice.size;
          payload['next'] = nextOffset < slice.size
              ? 'Call github_read_file with offset=$nextOffset to read the '
                    'next window; do not repeat the same offset.'
              : 'End of file.';
          result = jsonEncode(payload);
        }
        return result;
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'github_write_file',
    description:
        'Create or replace one whole file and commit it through the GitHub '
        'API. Use it for new files or a complete rewrite after reading to '
        'eof=true; for an existing file prefer github_edit_file. `content` '
        'must be the full file, never a github_read_file window or a '
        'reconstruction with placeholders. Refuses suspiciously small '
        'replacements unless `allowShrink` is true. Without `branch` it '
        'commits to the default branch; set `branch` plus `createBranch: true` '
        'to work on a review branch first. Returns the commit URL.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'repo': stringProperty(
          description: 'owner/name; defaults to the selected repo.',
        ),
        'path': stringProperty(description: 'File path inside the repo.'),
        'content': stringProperty(
          description: 'Complete new file content (UTF-8).',
        ),
        'message': stringProperty(description: 'Commit message.'),
        'branch': stringProperty(
          description: 'Target branch; empty = default branch.',
        ),
        'createBranch': boolProperty(
          description: 'Create `branch` from the default branch if missing.',
        ),
        'sha': stringProperty(
          description: 'Current blob sha; omit to look it up automatically.',
        ),
        'allowShrink': boolProperty(
          description:
              'Only true for an intentional large deletion after reading the '
              'whole file. Otherwise a much smaller replacement is refused.',
        ),
      },
      required: <String>['path', 'content', 'message'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final GithubChatRepo repo = await _resolveRepo(ref, arguments);
        final GithubRepoRepository repository = _repository(ref);
        final String path = requireString(arguments, 'path');
        final String message = requireString(arguments, 'message');
        final Object? content = arguments['content'];
        if (content is! String) {
          throw const GithubException(
            GithubFailure.validation,
            message: 'content must be a string',
          );
        }
        final String branch = _branchOf(repo, arguments);
        if (boolArg(arguments, 'createBranch', fallback: false)) {
          await repository.createBranch(
            fullName: repo.fullName,
            branch: branch,
            from: repo.defaultBranch,
          );
        }

        GithubFile? existing;
        try {
          existing = await repository.fetchFile(
            fullName: repo.fullName,
            path: path,
            branch: branch,
          );
        } on GithubException catch (error) {
          if (error.failure != GithubFailure.notFound) rethrow;
        }

        final String expectedSha = stringArg(arguments, 'sha');
        if (existing != null) {
          if (expectedSha.isNotEmpty && expectedSha != existing.sha) {
            throw const GithubException(
              GithubFailure.conflict,
              message:
                  'The file changed on GitHub (sha mismatch). Read it again '
                  'before writing.',
            );
          }
          final String? oldText = existing.text;
          if (oldText == null) {
            throw const GithubException(
              GithubFailure.validation,
              message:
                  'This file is binary, a symlink/submodule, or larger than '
                  '1 MB, so github_write_file will not overwrite it. Read it '
                  'with github_read_file and edit it on GitHub instead.',
            );
          }
          if (content == oldText) {
            throw const GithubException(
              GithubFailure.validation,
              message: 'Content is unchanged; nothing to commit.',
            );
          }
          if (!boolArg(arguments, 'allowShrink', fallback: false)) {
            final String? warning = githubPartialOverwriteWarning(
              oldContent: oldText,
              newContent: content,
            );
            if (warning != null) {
              throw GithubException(
                GithubFailure.validation,
                message: warning,
              );
            }
          }
        } else if (expectedSha.isNotEmpty) {
          throw const GithubException(
            GithubFailure.conflict,
            message:
                'The file does not exist on this branch; remove `sha` to '
                'create it.',
          );
        }

        final GithubFileCommit commit = await repository.saveFile(
          GithubFileChange(
            fullName: repo.fullName,
            path: path,
            branch: branch,
            content: content,
            message: message,
            sha: existing?.sha,
          ),
        );
        return jsonEncode(<String, Object?>{
          'repo': repo.fullName,
          'path': path,
          'branch': branch,
          'created': existing == null,
          'commit': commit.htmlUrl,
          'sha': commit.sha,
        });
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'github_edit_file',
    description:
        'Edit an existing text file by replacing exact snippets and commit '
        'it. Each `old` must match exactly once in the current file; include '
        'enough surrounding lines to be unique. All edits apply atomically, '
        'so use this instead of rewriting a whole file after reading a '
        'window.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'repo': stringProperty(
          description: 'owner/name; defaults to the selected repo.',
        ),
        'path': stringProperty(description: 'File path inside the repo.'),
        'message': stringProperty(description: 'Commit message.'),
        'branch': stringProperty(
          description: 'Target branch; empty = default branch.',
        ),
        'createBranch': boolProperty(
          description: 'Create `branch` from the default branch if missing.',
        ),
        'edits': <String, dynamic>{
          'type': 'array',
          'minItems': 1,
          'maxItems': 20,
          'items': <String, dynamic>{
            'type': 'object',
            'properties': <String, dynamic>{
              'old': stringProperty(
                description: 'Exact current text; must occur exactly once.',
              ),
              'new': stringProperty(
                description: 'Replacement text; empty deletes the snippet.',
              ),
            },
            'required': <String>['old', 'new'],
            'additionalProperties': false,
          },
        },
      },
      required: <String>['path', 'message', 'edits'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final GithubChatRepo repo = await _resolveRepo(ref, arguments);
        final GithubRepoRepository repository = _repository(ref);
        final String path = requireString(arguments, 'path');
        final String message = requireString(arguments, 'message');
        final List<GithubTextEdit> edits = _editsArg(arguments);
        final String branch = _branchOf(repo, arguments);
        if (boolArg(arguments, 'createBranch', fallback: false)) {
          await repository.createBranch(
            fullName: repo.fullName,
            branch: branch,
            from: repo.defaultBranch,
          );
        }

        final GithubFile file = await repository.fetchFile(
          fullName: repo.fullName,
          path: path,
          branch: branch,
        );
        final String? text = file.text;
        if (text == null) {
          throw const GithubException(
            GithubFailure.validation,
            message:
                'This file is binary or larger than 1 MB, so it cannot be '
                'edited through chat. Edit it on GitHub instead.',
          );
        }
        final String updated = applyGithubTextEdits(text, edits);
        if (updated == text) {
          throw const GithubException(
            GithubFailure.validation,
            message: 'Edits produced no change; nothing to commit.',
          );
        }
        final GithubFileCommit commit = await repository.saveFile(
          GithubFileChange(
            fullName: repo.fullName,
            path: path,
            branch: branch,
            content: updated,
            message: message,
            sha: file.sha,
          ),
        );
        return jsonEncode(<String, Object?>{
          'repo': repo.fullName,
          'path': path,
          'branch': branch,
          'edits': edits.length,
          'beforeLines': _lineCount(text),
          'afterLines': _lineCount(updated),
          'commit': commit.htmlUrl,
          'sha': commit.sha,
        });
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'github_create_branch',
    description:
        'Create a branch from the default branch (or from `from`). Idempotent: '
        'an existing branch is reported as success.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'repo': stringProperty(
          description: 'owner/name; defaults to the selected repo.',
        ),
        'branch': stringProperty(
          description: 'New branch name, e.g. feature/ai-edit',
        ),
        'from': stringProperty(
          description: 'Source branch; defaults to the default branch.',
        ),
      },
      required: <String>['branch'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final GithubChatRepo repo = await _resolveRepo(ref, arguments);
        final String branch = requireString(arguments, 'branch');
        await _repository(ref).createBranch(
          fullName: repo.fullName,
          branch: branch,
          from: stringArg(arguments, 'from'),
        );
        return jsonEncode(<String, Object?>{
          'repo': repo.fullName,
          'branch': branch,
          'ok': true,
        });
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'github_open_pr',
    description:
        'Open a pull request from `head` into `base` (defaults to the default '
        'branch). Use it after committing changes to a branch.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'repo': stringProperty(
          description: 'owner/name; defaults to the selected repo.',
        ),
        'title': stringProperty(description: 'Pull request title.'),
        'head': stringProperty(description: 'Source branch with the changes.'),
        'base': stringProperty(
          description: 'Target branch; defaults to the default branch.',
        ),
        'body': stringProperty(description: 'Pull request description.'),
      },
      required: <String>['title', 'head'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final GithubChatRepo repo = await _resolveRepo(ref, arguments);
        final String url = await _repository(ref).createPullRequest(
          fullName: repo.fullName,
          title: requireString(arguments, 'title'),
          head: requireString(arguments, 'head'),
          base: stringArg(arguments, 'base'),
          body: stringArg(arguments, 'body'),
        );
        return jsonEncode(<String, Object?>{
          'repo': repo.fullName,
          'pullRequest': url,
        });
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ];
  return tools
      .where(
        (ChatToolDefinition tool) => hasSelectedRepo
            ? tool.name != 'github_list_repos'
            : !_repoScopedTools.contains(tool.name),
      )
      .toList(growable: false);
}

GithubRepoRepository _repository(Ref ref) =>
    ref.read(githubRepoRepositoryProvider);

/// 参数里的 repo 优先；否则用输入栏选中的仓库。
Future<GithubChatRepo> _resolveRepo(
  Ref ref,
  Map<String, dynamic> arguments,
) async {
  final String explicit = stringArg(arguments, 'repo');
  if (explicit.isNotEmpty) {
    final GithubChatRepo? parsed = GithubChatRepo.parse(explicit);
    if (parsed == null) {
      throw const GithubException(
        GithubFailure.validation,
        message: 'repo must be owner/name',
      );
    }
    final GithubRepo detail = await _repository(ref).fetchRepo(parsed.fullName);
    return GithubChatRepo.fromRepo(detail);
  }
  final GithubChatRepo? selected = await ref.read(
    githubChatRepoSelectionProvider.future,
  );
  if (selected == null) {
    throw const GithubException(
      GithubFailure.validation,
      message:
          'No repository selected; ask the user to pick one in the chat '
          'composer or pass repo: "owner/name".',
    );
  }
  return selected;
}

String _branchOf(GithubChatRepo repo, Map<String, dynamic> arguments) {
  final String branch = stringArg(arguments, 'branch');
  return branch.isEmpty ? repo.defaultBranch : branch;
}

List<GithubTextEdit> _editsArg(Map<String, dynamic> arguments) {
  final Object? raw = arguments['edits'];
  if (raw is! List || raw.isEmpty) {
    throw const GithubException(
      GithubFailure.validation,
      message: 'edits must be a non-empty array of {old, new}',
    );
  }
  if (raw.length > 20) {
    throw const GithubException(
      GithubFailure.validation,
      message: 'at most 20 edits per call',
    );
  }
  final List<GithubTextEdit> edits = <GithubTextEdit>[];
  for (int i = 0; i < raw.length; i += 1) {
    final Object? item = raw[i];
    if (item is! Map) {
      throw GithubException(
        GithubFailure.validation,
        message: 'edit ${i + 1} must be an object with old and new',
      );
    }
    final Object? oldText = item['old'];
    final Object? newText = item['new'];
    if (oldText is! String || oldText.isEmpty) {
      throw GithubException(
        GithubFailure.validation,
        message: 'edit ${i + 1}: old must be a non-empty string',
      );
    }
    if (newText is! String) {
      throw GithubException(
        GithubFailure.validation,
        message: 'edit ${i + 1}: new must be a string (empty to delete)',
      );
    }
    edits.add(GithubTextEdit(oldText: oldText, newText: newText));
  }
  return edits;
}

int _lineCount(String text) => '\n'.allMatches(text).length + 1;

String _describe(Object error) {
  if (error is GithubException) {
    return <String>[
      error.failure.name,
      if (error.statusCode != null) 'HTTP ${error.statusCode}',
      if (error.message.isNotEmpty) error.message,
    ].join(' ');
  }
  return '$error';
}
