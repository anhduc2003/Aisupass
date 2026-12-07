import 'dart:async';

import 'package:Aisupass/common/widgets/loading.dart';
import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/features/github/domain/enums/github_failure.dart';
import 'package:Aisupass/features/github/domain/exceptions/github_exception.dart';
import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:Aisupass/features/github/domain/models/github_file_change.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_requests.dart';
import 'package:Aisupass/features/github/presentation/providers/github_actions_provider.dart';
import 'package:Aisupass/features/github/presentation/providers/github_repo_providers.dart';
import 'package:Aisupass/features/github/presentation/utils/github_failure_text.dart';
import 'package:Aisupass/features/github/presentation/utils/github_links.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_commit_dialog.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_error_view.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 文件查看与编辑页。
///
/// 走 Contents API：加载时拿 sha，提交时带回去做乐观锁；sha 变了 GitHub
/// 会回 409，页面提示重新加载，避免覆盖别人刚提交的内容。
class GithubFilePage extends HookConsumerWidget {
  const GithubFilePage({
    super.key,
    required this.fullName,
    required this.path,
    required this.branch,
    this.isNew = false,
  });

  final String fullName;
  final String path;
  final String branch;
  final bool isNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final TextEditingController controller = useTextEditingController();
    final ValueNotifier<String?> initialText = useState<String?>(null);
    final ValueNotifier<String> sha = useState<String>('');
    final ValueNotifier<bool> preview = useState<bool>(false);
    final ValueNotifier<bool> saving = useState<bool>(false);

    final GithubFileRequest request = GithubFileRequest(
      fullName: fullName,
      path: path,
      branch: branch,
    );
    final AsyncValue<GithubFile>? fileAsync = isNew
        ? null
        : ref.watch(githubFileProvider(request));
    final GithubRepo? repo = ref
        .watch(githubRepoDetailProvider(fullName))
        .value;
    final bool canEdit = repo?.canEdit ?? true;

    useEffect(() {
      if (isNew) {
        if (initialText.value == null) {
          controller.text = '';
          initialText.value = '';
        }
        return null;
      }
      final GithubFile? file = fileAsync?.value;
      if (file != null && initialText.value == null) {
        controller.text = file.text ?? '';
        initialText.value = controller.text;
        sha.value = file.sha;
      }
      return null;
    }, <Object?>[isNew, fileAsync?.value]);

    final String fileName = path.split('/').last;

    bool getDirty() => controller.text != (initialText.value ?? '');

    Future<void> save() async {
      if (saving.value || !canEdit) return;
      final String? message = await showGithubCommitDialog(
        context,
        initialMessage: '${isNew ? 'Create' : 'Update'} $fileName',
      );
      if (message == null || !context.mounted) return;

      saving.value = true;
      try {
        final GithubFileCommit commit = await ref
            .read(githubRepoActionsProvider)
            .saveFile(
              GithubFileChange(
                fullName: fullName,
                path: path,
                branch: branch,
                content: controller.text,
                message: message,
                sha: isNew ? null : sha.value,
              ),
            );
        if (!context.mounted) return;
        ToastMessage.success(l10n.githubCommitSuccess(commit.shortSha));
        allowPopAndClose(context, true);
      } catch (error) {
        if (!context.mounted) return;
        saving.value = false;
        if (error is GithubException &&
            error.failure == GithubFailure.conflict) {
          final bool reload =
              await showDialog<bool>(
                context: context,
                builder: (BuildContext context) => AlertDialog(
                  title: Text(l10n.githubErrorConflict),
                  content: Text(l10n.githubErrorConflict),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(l10n.githubCancel),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(l10n.githubRetry),
                    ),
                  ],
                ),
              ) ??
              false;
          if (reload && context.mounted) {
            initialText.value = null;
            sha.value = '';
            ref.invalidate(githubFileProvider(request));
          }
          return;
        }
        ToastMessage.error(
          l10n.githubCommitFailed(githubFailureText(l10n, error)),
        );
      }
    }

    Future<void> deleteFile() async {
      final GithubFile? file = fileAsync?.value;
      if (isNew || file == null || file.sha.isEmpty) return;
      final bool deleted =
          await showDialog<bool>(
            context: context,
            builder: (BuildContext context) => _DeleteFileDialog(
              fullName: fullName,
              path: path,
              branch: branch,
              sha: file.sha,
              initialMessage: 'Delete $fileName',
            ),
          ) ??
          false;
      if (deleted && context.mounted) {
        ToastMessage.success(l10n.githubFileDeleted(path));
        allowPopAndClose(context, true);
      }
    }

    Future<void> handleBack() async {
      if (saving.value) return;
      if (!getDirty()) {
        Navigator.of(context).pop();
        return;
      }
      final bool leave =
          await showDialog<bool>(
            context: context,
            builder: (BuildContext context) => AlertDialog(
              title: Text(l10n.githubUnsavedTitle),
              content: Text(l10n.githubUnsavedBody),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l10n.githubStay),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l10n.githubLeave),
                ),
              ],
            ),
          ) ??
          false;
      if (leave && context.mounted) Navigator.of(context).pop();
    }

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) unawaited(handleBack());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isNew ? l10n.githubFileNewTitle : fileName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: <Widget>[
            if (_isMarkdownPath(path) && (isNew || fileAsync?.value != null))
              IconButton(
                tooltip: l10n.githubFilePreview,
                onPressed: () => preview.value = !preview.value,
                icon: Icon(
                  preview.value
                      ? Icons.edit_outlined
                      : Icons.visibility_outlined,
                  size: 21.sp,
                ),
              ),
            PopupMenuButton<String>(
              tooltip: l10n.githubDetails,
              onSelected: (String action) {
                switch (action) {
                  case 'open':
                    unawaited(
                      openExternalLink(
                        context,
                        githubFileUrl(fullName, path, branch),
                      ),
                    );
                  case 'copy':
                    unawaited(
                      copyGithubText(context, path, l10n.githubPathCopied),
                    );
                  case 'delete':
                    unawaited(deleteFile());
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                if (!isNew)
                  PopupMenuItem<String>(
                    value: 'open',
                    child: _MenuRow(
                      icon: Icons.open_in_new_rounded,
                      label: l10n.githubFileMenuOpen,
                    ),
                  ),
                PopupMenuItem<String>(
                  value: 'copy',
                  child: _MenuRow(
                    icon: Icons.copy_rounded,
                    label: l10n.githubCopyPath,
                  ),
                ),
                if (!isNew && canEdit)
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: _MenuRow(
                      icon: Icons.delete_outline_rounded,
                      label: l10n.githubFileMenuDelete,
                      danger: true,
                    ),
                  ),
              ],
              offset: const Offset(0, 40),
            ),
            SizedBox(width: 6.w),
          ],
        ),
        floatingActionButton: _SaveButton(
          controller: controller,
          initialText: initialText,
          isNew: isNew,
          canEdit: canEdit && (isNew || fileAsync?.value?.isEditable == true),
          saving: saving,
          onSave: save,
        ),
        body: isNew
            ? _FileEditor(
                controller: controller,
                fullName: fullName,
                path: path,
                branch: branch,
                sha: sha.value,
                preview: preview.value,
                isMarkdown: _isMarkdownPath(path),
                readOnly: !canEdit || saving.value,
              )
            : fileAsync!.when(
                loading: () => const Loading(),
                error: (Object error, StackTrace stackTrace) => GithubErrorView(
                  error: error,
                  message: l10n.githubFileLoadFailed(
                    githubFailureText(l10n, error),
                  ),
                  onRetry: () => ref.invalidate(githubFileProvider(request)),
                ),
                data: (GithubFile file) {
                  if (!file.isEditable) {
                    return _NotEditableView(
                      file: file,
                      fullName: fullName,
                      branch: branch,
                    );
                  }
                  return _FileEditor(
                    controller: controller,
                    fullName: fullName,
                    path: path,
                    branch: branch,
                    sha: file.sha,
                    preview: preview.value,
                    isMarkdown: file.isMarkdown,
                    readOnly: !canEdit || saving.value,
                  );
                },
              ),
      ),
    );
  }

  void allowPopAndClose(BuildContext context, Object? result) {
    Navigator.of(context).pop(result);
  }
}

String _shortBranchLabel(String branch) =>
    branch.length <= 24 ? branch : '${branch.substring(0, 21)}…';

bool _isMarkdownPath(String path) {
  final String lower = path.toLowerCase();
  return lower.endsWith('.md') || lower.endsWith('.markdown');
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color color = danger
        ? context.colorScheme.error
        : context.colorScheme.onSurface;
    return Row(
      children: <Widget>[
        Icon(icon, size: 18.sp, color: color),
        SizedBox(width: 10.w),
        Text(
          label,
          style: TextStyle(fontSize: 13.sp, color: color),
        ),
      ],
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    required this.controller,
    required this.initialText,
    required this.isNew,
    required this.canEdit,
    required this.saving,
    required this.onSave,
  });

  final TextEditingController controller;
  final ValueNotifier<String?> initialText;
  final bool isNew;
  final bool canEdit;
  final ValueNotifier<bool> saving;
  final Future<void> Function() onSave;

  @override
  Widget build(BuildContext context) {
    if (!canEdit) return const SizedBox.shrink();
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (BuildContext context, TextEditingValue value, Widget? _) {
        final bool dirty = isNew || value.text != (initialText.value ?? '');
        return ValueListenableBuilder<bool>(
          valueListenable: saving,
          builder: (BuildContext context, bool isSaving, Widget? _) {
            if (isSaving) {
              return FloatingActionButton.extended(
                onPressed: null,
                icon: SizedBox(
                  width: 16.w,
                  height: 16.w,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
                label: Text(context.l10n.githubCommitAction),
              );
            }
            return FloatingActionButton.extended(
              onPressed: dirty ? onSave : null,
              icon: Icon(Icons.check_rounded, size: 20.sp),
              label: Text(context.l10n.githubCommitAction),
            );
          },
        );
      },
    );
  }
}

class _FileEditor extends StatelessWidget {
  const _FileEditor({
    required this.controller,
    required this.fullName,
    required this.path,
    required this.branch,
    required this.sha,
    required this.preview,
    required this.isMarkdown,
    required this.readOnly,
  });

  final TextEditingController controller;
  final String fullName;
  final String path;
  final String branch;
  final String sha;
  final bool preview;
  final bool isMarkdown;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;

    return Column(
      children: <Widget>[
        _FileMetaBar(path: path, branch: branch, sha: sha),
        Expanded(
          child: preview && isMarkdown
              ? SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 80.h),
                  child: MarkdownBody(
                    data: controller.text,
                    selectable: true,
                    onTapLink: (String text, String? href, String title) {
                      if (href == null) return;
                      final String? link = GithubLinks.resolveMarkdownLink(
                        href: href,
                        fullName: fullName,
                        branch: branch,
                        sourcePath: path,
                      );
                      if (link != null) {
                        unawaited(openExternalLink(context, link));
                      }
                    },
                  ),
                )
              : Container(
                  width: double.infinity,
                  color: isDark
                      ? scheme.onSurface.withValues(alpha: 0.02)
                      : scheme.surface,
                  child: TextField(
                    controller: controller,
                    readOnly: readOnly,
                    expands: true,
                    maxLines: null,
                    minLines: null,
                    textAlignVertical: TextAlignVertical.top,
                    keyboardType: TextInputType.multiline,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12.5.sp,
                      height: 1.45,
                      color: scheme.onSurface,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.fromLTRB(
                        14.w,
                        12.h,
                        14.w,
                        90.h,
                      ),
                    ),
                  ),
                ),
        ),
        _StatusBar(controller: controller, branch: branch, readOnly: readOnly),
      ],
    );
  }
}

class _FileMetaBar extends StatelessWidget {
  const _FileMetaBar({
    required this.path,
    required this.branch,
    required this.sha,
  });

  final String path;
  final String branch;
  final String sha;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final String shortSha = sha.length <= 7 ? sha : sha.substring(0, 7);
    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 6.h, 14.w, 6.h),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.03),
        border: Border(
          bottom: BorderSide(color: scheme.outline.withValues(alpha: 0.12)),
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.description_outlined,
            size: 14.sp,
            color: scheme.onSurfaceVariant,
          ),
          SizedBox(width: 5.w),
          Expanded(
            child: Text(
              path,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5.sp,
                fontFamily: 'monospace',
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          _MetaChip(
            icon: Icons.call_split_rounded,
            label: _shortBranchLabel(branch),
          ),
          if (shortSha.isNotEmpty) ...<Widget>[
            SizedBox(width: 6.w),
            _MetaChip(icon: Icons.tag_rounded, label: shortSha),
          ],
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 11.sp, color: scheme.onSurfaceVariant),
        SizedBox(width: 3.w),
        Text(
          label,
          style: TextStyle(fontSize: 10.sp, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.controller,
    required this.branch,
    required this.readOnly,
  });

  final TextEditingController controller;
  final String branch;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (BuildContext context, TextEditingValue value, Widget? _) {
        final int lineCount = '\n'.allMatches(value.text).length + 1;
        return Container(
          padding: EdgeInsets.fromLTRB(14.w, 5.h, 14.w, 5.h),
          decoration: BoxDecoration(
            color: scheme.onSurface.withValues(alpha: 0.03),
            border: Border(
              top: BorderSide(color: scheme.outline.withValues(alpha: 0.12)),
            ),
          ),
          child: Row(
            children: <Widget>[
              Text(
                l10n.githubLinesCount(lineCount),
                style: TextStyle(
                  fontSize: 10.sp,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              SizedBox(width: 10.w),
              Text(
                l10n.githubCharsCount(value.text.length),
                style: TextStyle(
                  fontSize: 10.sp,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              if (readOnly)
                Text(
                  l10n.githubReadOnly,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: scheme.error,
                  ),
                )
              else
                _MetaChip(
                  icon: Icons.call_split_rounded,
                  label: _shortBranchLabel(branch),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _NotEditableView extends StatelessWidget {
  const _NotEditableView({
    required this.file,
    required this.fullName,
    required this.branch,
  });

  final GithubFile file;
  final String fullName;
  final String branch;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final String message = file.isTooLarge
        ? l10n.githubFileTooLarge
        : file.isBinary
        ? l10n.githubFileBinary
        : l10n.githubFileNotEditable;

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.insert_drive_file_outlined,
                size: 42.sp,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
              ),
              SizedBox(height: 12.h),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  height: 1.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 16.h),
              OutlinedButton.icon(
                onPressed: () => unawaited(
                  openExternalLink(
                    context,
                    file.htmlUrl.isEmpty
                        ? githubFileUrl(fullName, file.path, branch)
                        : file.htmlUrl,
                  ),
                ),
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(l10n.githubFileMenuOpen),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeleteFileDialog extends HookConsumerWidget {
  const _DeleteFileDialog({
    required this.fullName,
    required this.path,
    required this.branch,
    required this.sha,
    required this.initialMessage,
  });

  final String fullName;
  final String path;
  final String branch;
  final String sha;
  final String initialMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextEditingController controller = useTextEditingController(
      text: initialMessage,
    );
    final ValueNotifier<bool> busy = useState<bool>(false);
    final ValueNotifier<String?> error = useState<String?>(null);
    final ColorScheme scheme = context.colorScheme;

    Future<void> submit() async {
      if (busy.value) return;
      final String message = controller.text.trim();
      if (message.isEmpty) {
        error.value = context.l10n.githubCommitMessageRequired;
        return;
      }
      busy.value = true;
      error.value = null;
      try {
        await ref
            .read(githubRepoActionsProvider)
            .deleteFile(
              GithubFileDeletion(
                fullName: fullName,
                path: path,
                branch: branch,
                sha: sha,
                message: message,
              ),
            );
        if (!context.mounted) return;
        Navigator.of(context).pop(true);
      } catch (failure) {
        if (!context.mounted) return;
        busy.value = false;
        error.value = context.l10n.githubCommitFailed(
          githubFailureText(context.l10n, failure),
        );
      }
    }

    return AlertDialog(
      title: Text(context.l10n.githubDeleteFileTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              context.l10n.githubDeleteFileBody(path, branch),
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              autofocus: true,
              maxLines: 2,
              minLines: 1,
              style: TextStyle(fontSize: 13.5, color: scheme.onSurface),
              decoration: InputDecoration(
                labelText: context.l10n.githubCommitMessageLabel,
              ),
            ),
            if (error.value != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                error.value!,
                style: TextStyle(fontSize: 12, color: scheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: busy.value ? null : () => Navigator.of(context).pop(false),
          child: Text(context.l10n.githubCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: scheme.error),
          onPressed: busy.value ? null : submit,
          child: busy.value
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.l10n.githubDeleteFileAction),
        ),
      ],
    );
  }
}
