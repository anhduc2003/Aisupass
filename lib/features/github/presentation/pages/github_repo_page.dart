import 'dart:async';

import 'package:Aisupass/common/widgets/loading.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/routes/app_route.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/features/github/domain/models/github_branch.dart';
import 'package:Aisupass/features/github/domain/models/github_commit.dart';
import 'package:Aisupass/features/github/domain/models/github_content.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_requests.dart';
import 'package:Aisupass/features/github/domain/utils/github_rules.dart';
import 'package:Aisupass/features/github/presentation/providers/github_repo_providers.dart';
import 'package:Aisupass/features/github/presentation/utils/github_failure_text.dart';
import 'package:Aisupass/features/github/presentation/utils/github_format.dart';
import 'package:Aisupass/features/github/presentation/utils/github_language_color.dart';
import 'package:Aisupass/features/github/presentation/utils/github_links.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_avatar.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_branch_picker.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_error_view.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_form_field.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_repo_sheets.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 仓库详情页：概览、文件浏览与提交记录。
class GithubRepoPage extends HookConsumerWidget {
  const GithubRepoPage({super.key, required this.fullName});

  final String fullName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<GithubRepo> detail = ref.watch(
      githubRepoDetailProvider(fullName),
    );
    final ValueNotifier<int> tab = useState<int>(0);
    final ValueNotifier<String> branch = useState<String>('');
    final ValueNotifier<String> path = useState<String>('');
    final GithubRepo? repo = detail.value;
    // 详情刚到时 branch 还是空串，先用默认分支，避免先按空 ref 请求一次。
    final String activeBranch = branch.value.isEmpty
        ? (repo?.defaultBranch ?? '')
        : branch.value;

    useEffect(() {
      if (branch.value.isEmpty &&
          repo != null &&
          repo.defaultBranch.isNotEmpty) {
        branch.value = repo.defaultBranch;
      }
      return null;
    }, <Object?>[repo?.defaultBranch]);

    Future<void> deleteRepo(GithubRepo current) async {
      final bool deleted = await showGithubDeleteRepoDialog(context, current);
      if (deleted && context.mounted) context.pop();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          repo?.name ?? fullName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          if (repo != null)
            PopupMenuButton<_RepoAction>(
              tooltip: l10n.githubDetails,
              onSelected: (_RepoAction action) {
                switch (action) {
                  case _RepoAction.open:
                    unawaited(openExternalLink(context, repo.htmlUrl));
                  case _RepoAction.clone:
                    unawaited(
                      copyGithubText(
                        context,
                        repo.cloneUrl,
                        l10n.githubCloneUrlCopied,
                      ),
                    );
                  case _RepoAction.edit:
                    unawaited(showGithubEditRepoSheet(context, repo));
                  case _RepoAction.delete:
                    unawaited(deleteRepo(repo));
                }
              },
              itemBuilder: (BuildContext context) =>
                  <PopupMenuEntry<_RepoAction>>[
                    PopupMenuItem<_RepoAction>(
                      value: _RepoAction.open,
                      child: _MenuRow(
                        icon: Icons.open_in_new_rounded,
                        label: l10n.githubOpenOnGithub,
                      ),
                    ),
                    PopupMenuItem<_RepoAction>(
                      value: _RepoAction.clone,
                      child: _MenuRow(
                        icon: Icons.copy_rounded,
                        label: l10n.githubCopyCloneUrl,
                      ),
                    ),
                    if (repo.canManage) ...<PopupMenuEntry<_RepoAction>>[
                      PopupMenuItem<_RepoAction>(
                        value: _RepoAction.edit,
                        child: _MenuRow(
                          icon: Icons.edit_outlined,
                          label: l10n.githubEditRepo,
                        ),
                      ),
                      PopupMenuItem<_RepoAction>(
                        value: _RepoAction.delete,
                        child: _MenuRow(
                          icon: Icons.delete_outline_rounded,
                          label: l10n.githubDeleteRepo,
                          danger: true,
                        ),
                      ),
                    ],
                  ],
              offset: const Offset(0, 40),
            ),
          SizedBox(width: 6.w),
        ],
      ),
      body: detail.when(
        loading: () => const Loading(),
        error: (Object error, StackTrace stackTrace) => GithubErrorView(
          error: error,
          onRetry: () => ref.invalidate(githubRepoDetailProvider(fullName)),
        ),
        data: (GithubRepo repo) => Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isDesktopPlatform ? 920 : double.infinity,
            ),
            child: Column(
              children: <Widget>[
                _RepoHeader(repo: repo),
                _RepoTabBar(
                  selected: tab.value,
                  onChanged: (int value) => tab.value = value,
                ),
                Expanded(
                  child: switch (tab.value) {
                    0 => _OverviewTab(
                      repo: repo,
                      branch: activeBranch,
                      onDelete: () => deleteRepo(repo),
                    ),
                    1 => _FilesTab(
                      repo: repo,
                      branch: activeBranch,
                      path: path.value,
                      onBranchChanged: (String value) {
                        branch.value = value;
                        path.value = '';
                      },
                      onPathChanged: (String value) => path.value = value,
                    ),
                    _ => _CommitsTab(
                      repo: repo,
                      branch: activeBranch,
                      onBranchChanged: (String value) {
                        branch.value = value;
                      },
                    ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _RepoAction { open, clone, edit, delete }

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

/// 仓库头部：名称、描述与指标。
class _RepoHeader extends StatelessWidget {
  const _RepoHeader({required this.repo});

  final GithubRepo repo;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;

    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 10.h),
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: scheme.outline.withValues(alpha: isDark ? 0.28 : 0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  repo.isFork
                      ? Icons.call_split_rounded
                      : Icons.folder_special_rounded,
                  size: 22.sp,
                  color: scheme.primary,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      repo.fullName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      repo.description.trim().isEmpty
                          ? l10n.githubRepoDescEmpty
                          : repo.description.trim(),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        height: 1.45,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            children: <Widget>[
              _HeaderChip(
                icon: repo.isPrivate
                    ? Icons.lock_rounded
                    : Icons.public_rounded,
                label: repo.isPrivate ? l10n.githubPrivate : l10n.githubPublic,
              ),
              if (repo.isArchived)
                _HeaderChip(
                  icon: Icons.archive_rounded,
                  label: l10n.githubArchived,
                ),
              if (repo.language.isNotEmpty)
                _HeaderChip(
                  icon: Icons.circle,
                  iconSize: 8.sp,
                  iconColor: githubLanguageColor(repo.language, scheme.primary),
                  label: repo.language,
                ),
              _HeaderChip(icon: Icons.star_rounded, label: '${repo.stars}'),
              _HeaderChip(
                icon: Icons.call_split_rounded,
                label: '${repo.forks}',
              ),
              _HeaderChip(
                icon: Icons.schedule_rounded,
                label: formatGithubRelativeTime(
                  context,
                  repo.pushedAt ?? repo.updatedAt,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({
    required this.icon,
    required this.label,
    this.iconColor,
    this.iconSize,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(7.r),
        border: Border.all(color: scheme.outline.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            icon,
            size: iconSize ?? 12.sp,
            color: iconColor ?? scheme.onSurfaceVariant,
          ),
          SizedBox(width: 4.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _RepoTabBar extends StatelessWidget {
  const _RepoTabBar({required this.selected, required this.onChanged});

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final List<String> labels = <String>[
      l10n.githubTabOverview,
      l10n.githubTabFiles,
      l10n.githubTabCommits,
    ];
    final ColorScheme scheme = context.colorScheme;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(11.r),
      ),
      padding: EdgeInsets.all(3.w),
      child: Row(
        children: <Widget>[
          for (int index = 0; index < labels.length; index += 1)
            Expanded(
              child: Semantics(
                button: true,
                selected: index == selected,
                child: GestureDetector(
                  onTap: () => onChanged(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    padding: EdgeInsets.symmetric(vertical: 7.h),
                    decoration: BoxDecoration(
                      color: index == selected
                          ? scheme.surface
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8.r),
                      boxShadow: index == selected
                          ? <BoxShadow>[
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      labels[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        fontWeight: index == selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: index == selected
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OverviewTab extends ConsumerWidget {
  const _OverviewTab({
    required this.repo,
    required this.branch,
    required this.onDelete,
  });

  final GithubRepo repo;
  final String branch;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final GithubReadmeRequest request = GithubReadmeRequest(
      fullName: repo.fullName,
      branch: branch,
    );
    final AsyncValue<GithubFile?> readme = ref.watch(
      githubReadmeProvider(request),
    );

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(githubRepoDetailProvider(repo.fullName));
        ref.invalidate(githubReadmeProvider(request));
        try {
          await ref.read(githubReadmeProvider(request).future);
        } catch (_) {
          // README 区域会显示失败态。
        }
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 36.h),
        children: <Widget>[
          _SectionCard(
            title: l10n.githubReadmeTitle,
            child: readme.when(
              loading: () => Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: const Loading(),
              ),
              error: (Object error, StackTrace stackTrace) => GithubErrorView(
                error: error,
                compact: true,
                message: l10n.githubReadmeFailed,
                onRetry: () => ref.invalidate(githubReadmeProvider(request)),
              ),
              data: (GithubFile? file) {
                final String? text = file?.text;
                if (text == null || text.trim().isEmpty) {
                  return Text(
                    l10n.githubReadmeEmpty,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  );
                }
                return MarkdownBody(
                  data: text,
                  selectable: true,
                  onTapLink: (String text, String? href, String title) {
                    if (href == null) return;
                    final String? link = GithubLinks.resolveMarkdownLink(
                      href: href,
                      fullName: repo.fullName,
                      branch: branch,
                      sourcePath: file?.path ?? 'README.md',
                    );
                    if (link != null) {
                      unawaited(openExternalLink(context, link));
                    }
                  },
                  styleSheet: MarkdownStyleSheet.fromTheme(context.theme)
                      .copyWith(
                        p: TextStyle(
                          fontSize: 12.5.sp,
                          height: 1.62,
                          color: context.colorScheme.onSurface.withValues(
                            alpha: 0.92,
                          ),
                        ),
                        code: TextStyle(
                          fontSize: 11.5.sp,
                          color: context.colorScheme.onSurface,
                        ),
                      ),
                );
              },
            ),
          ),
          SizedBox(height: 12.h),
          _RepoDetailsCard(repo: repo),
          if (repo.canManage) ...<Widget>[
            SizedBox(height: 12.h),
            _DangerCard(onDelete: onDelete),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;
    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 13.h),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: scheme.outline.withValues(alpha: isDark ? 0.28 : 0.14),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
            ),
          ),
          SizedBox(height: 9.h),
          child,
        ],
      ),
    );
  }
}

class _RepoDetailsCard extends StatelessWidget {
  const _RepoDetailsCard({required this.repo});

  final GithubRepo repo;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String language = repo.language.isEmpty
        ? l10n.githubNotSet
        : repo.language;

    return _SectionCard(
      title: l10n.githubDetails,
      child: Column(
        children: <Widget>[
          _DetailRow(label: l10n.githubOwner, value: repo.owner),
          _DetailRow(
            label: l10n.githubVisibility,
            value: repo.isPrivate ? l10n.githubPrivate : l10n.githubPublic,
          ),
          _DetailRow(
            label: l10n.githubDefaultBranchLabel,
            value: repo.defaultBranch.isEmpty
                ? l10n.githubNotSet
                : repo.defaultBranch,
          ),
          _DetailRow(label: l10n.githubLanguage, value: language),
          _DetailRow(
            label: l10n.githubSize,
            value: formatGithubRepoSize(repo.sizeKb),
          ),
          _DetailRow(
            label: l10n.githubIssuesCount,
            value: '${repo.openIssues}',
          ),
          _DetailRow(
            label: l10n.githubHomepage,
            value: repo.homepage.isEmpty ? l10n.githubNotSet : repo.homepage,
            onTap: repo.homepage.isEmpty
                ? null
                : () => unawaited(openExternalLink(context, repo.homepage)),
            trailingIcon: repo.homepage.isEmpty
                ? null
                : Icons.open_in_new_rounded,
          ),
          _DetailRow(
            label: l10n.githubCopyCloneUrl,
            value: repo.cloneUrl,
            onTap: () => unawaited(
              copyGithubText(context, repo.cloneUrl, l10n.githubCloneUrlCopied),
            ),
            trailingIcon: Icons.copy_rounded,
            monospace: true,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.onTap,
    this.trailingIcon,
    this.monospace = false,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final IconData? trailingIcon;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final Widget row = Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 112.w,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.5.sp,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5.sp,
                height: 1.4,
                fontFamily: monospace ? 'monospace' : null,
                color: scheme.onSurface,
              ),
            ),
          ),
          if (trailingIcon != null) ...<Widget>[
            SizedBox(width: 6.w),
            Icon(trailingIcon, size: 14.sp, color: scheme.onSurfaceVariant),
          ],
        ],
      ),
    );

    if (onTap == null) return row;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6.r),
      child: row,
    );
  }
}

class _DangerCard extends StatelessWidget {
  const _DangerCard({required this.onDelete});

  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 13.h),
      decoration: BoxDecoration(
        color: scheme.error.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: scheme.error.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.githubDangerZone,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: scheme.error,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            l10n.githubDangerZoneHint,
            style: TextStyle(
              fontSize: 11.sp,
              height: 1.45,
              color: scheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 8.h),
          OutlinedButton.icon(
            onPressed: onDelete,
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error.withValues(alpha: 0.5)),
            ),
            icon: Icon(Icons.delete_outline_rounded, size: 17.sp),
            label: Text(l10n.githubDeleteRepo),
          ),
        ],
      ),
    );
  }
}

class _FilesTab extends ConsumerWidget {
  const _FilesTab({
    required this.repo,
    required this.branch,
    required this.path,
    required this.onBranchChanged,
    required this.onPathChanged,
  });

  final GithubRepo repo;
  final String branch;
  final String path;
  final ValueChanged<String> onBranchChanged;
  final ValueChanged<String> onPathChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<GithubBranch>> branches = ref.watch(
      githubBranchesProvider(repo.fullName),
    );
    final GithubContentsRequest request = GithubContentsRequest(
      fullName: repo.fullName,
      path: path,
      branch: branch,
    );
    final AsyncValue<GithubDirectory> contents = ref.watch(
      githubContentsProvider(request),
    );

    Future<void> addFile() async {
      final String? newPath = await _showNewFileDialog(context);
      if (newPath == null || !context.mounted) return;
      final bool? created = await context.push<bool>(
        AppRoute.githubFilePath(
          fullName: repo.fullName,
          path: newPath,
          branch: branch,
          isNew: true,
        ),
      );
      if (created == true) {
        final int slash = newPath.lastIndexOf('/');
        onPathChanged(slash <= 0 ? '' : newPath.substring(0, slash));
      }
    }

    return Column(
      children: <Widget>[
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 10.w, 4.h),
          child: Row(
            children: <Widget>[
              GithubBranchPicker(
                value: branch,
                branches: branches.value ?? const <GithubBranch>[],
                loading: branches.isLoading,
                onChanged: onBranchChanged,
              ),
              const Spacer(),
              if (repo.canEdit)
                IconButton(
                  onPressed: addFile,
                  icon: Icon(Icons.note_add_outlined, size: 21.sp),
                  tooltip: l10n.githubAddFile,
                ),
            ],
          ),
        ),
        if (branches.hasError)
          _BranchErrorHint(
            message: l10n.githubBranchesFailed(
              githubFailureText(l10n, branches.error!),
            ),
            onRetry: () =>
                ref.invalidate(githubBranchesProvider(repo.fullName)),
          ),
        if (path.isNotEmpty)
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 2.h),
            child: _Breadcrumbs(
              repoName: repo.name,
              path: path,
              onSelected: onPathChanged,
            ),
          ),
        Expanded(
          child: contents.when(
            loading: () => const Loading(),
            error: (Object error, StackTrace stackTrace) => GithubErrorView(
              error: error,
              message: l10n.githubDirectoryFailed(
                githubFailureText(l10n, error),
              ),
              onRetry: () => ref.invalidate(githubContentsProvider(request)),
            ),
            data: (GithubDirectory directory) {
              final List<GithubContentEntry> entries = directory.sortedEntries;
              if (entries.isEmpty) {
                return Center(
                  child: Text(
                    l10n.githubEmptyDirectory,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () async {
                  try {
                    final Future<GithubDirectory> next = ref.refresh(
                      githubContentsProvider(request).future,
                    );
                    await next;
                  } catch (_) {
                    // 失败态由目录区域展示。
                  }
                },
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 30.h),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    indent: 44.w,
                    endIndent: 6.w,
                    color: context.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final GithubContentEntry entry = entries[index];
                    return _FileRow(
                      entry: entry,
                      onTap: () {
                        if (entry.isDirectory) {
                          onPathChanged(entry.path);
                          return;
                        }
                        unawaited(
                          context.push<bool>(
                            AppRoute.githubFilePath(
                              fullName: repo.fullName,
                              path: entry.path,
                              branch: branch,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BranchErrorHint extends StatelessWidget {
  const _BranchErrorHint({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 4.h),
      child: InkWell(
        onTap: onRetry,
        borderRadius: BorderRadius.circular(6.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.5.sp,
              height: 1.4,
              color: context.colorScheme.error,
            ),
          ),
        ),
      ),
    );
  }
}

class _Breadcrumbs extends StatelessWidget {
  const _Breadcrumbs({
    required this.repoName,
    required this.path,
    required this.onSelected,
  });

  final String repoName;
  final String path;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final List<String> segments = path.split('/');
    return SizedBox(
      height: 28.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: <Widget>[
          _Crumb(label: repoName, onTap: () => onSelected('')),
          for (int index = 0; index < segments.length; index += 1) ...<Widget>[
            _CrumbSeparator(),
            _Crumb(
              label: segments[index],
              onTap: () => onSelected(segments.take(index + 1).join('/')),
            ),
          ],
        ],
      ),
    );
  }
}

class _Crumb extends StatelessWidget {
  const _Crumb({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Center(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              color: scheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _CrumbSeparator extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: Icon(
      Icons.chevron_right_rounded,
      size: 14.sp,
      color: context.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
    ),
  );
}

class _FileRow extends StatelessWidget {
  const _FileRow({required this.entry, required this.onTap});

  final GithubContentEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool isDir = entry.isDirectory;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 9.h),
        child: Row(
          children: <Widget>[
            Icon(
              _iconFor(entry),
              size: 19.sp,
              color: isDir ? const Color(0xFFE0A63C) : scheme.onSurfaceVariant,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Text(
                entry.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  fontWeight: isDir ? FontWeight.w600 : FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
            ),
            if (!isDir && entry.size > 0)
              Text(
                formatGithubFileSize(entry.size),
                style: TextStyle(
                  fontSize: 10.sp,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            SizedBox(width: 6.w),
            Icon(
              isDir ? Icons.chevron_right_rounded : Icons.edit_outlined,
              size: 16.sp,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.65),
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(GithubContentEntry entry) {
    if (entry.isDirectory) return Icons.folder_rounded;
    final String name = entry.name.toLowerCase();
    if (name.endsWith('.md') || name.endsWith('.markdown')) {
      return Icons.description_outlined;
    }
    if (name.endsWith('.png') ||
        name.endsWith('.jpg') ||
        name.endsWith('.jpeg') ||
        name.endsWith('.webp') ||
        name.endsWith('.gif') ||
        name.endsWith('.svg')) {
      return Icons.image_outlined;
    }
    if (name.endsWith('.dart') ||
        name.endsWith('.kt') ||
        name.endsWith('.java') ||
        name.endsWith('.py') ||
        name.endsWith('.rs') ||
        name.endsWith('.ts') ||
        name.endsWith('.js') ||
        name.endsWith('.c') ||
        name.endsWith('.cpp') ||
        name.endsWith('.h') ||
        name.endsWith('.go') ||
        name.endsWith('.sh')) {
      return Icons.code_rounded;
    }
    return Icons.insert_drive_file_outlined;
  }
}

Future<String?> _showNewFileDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (BuildContext context) => const _NewFileDialog(),
  );
}

class _NewFileDialog extends HookWidget {
  const _NewFileDialog();

  @override
  Widget build(BuildContext context) {
    final TextEditingController controller = useTextEditingController();
    final ValueNotifier<String?> error = useState<String?>(null);
    final String text = useListenable(controller).value.text;
    final bool valid = isValidGithubFilePath(text);
    final ColorScheme scheme = context.colorScheme;

    void submit() {
      if (!valid) {
        error.value = context.l10n.githubFilePathInvalid;
        return;
      }
      Navigator.of(context).pop(normalizeGithubFilePath(text));
    }

    return AlertDialog(
      title: Text(context.l10n.githubAddFileTitle),
      content: SizedBox(
        width: 420,
        child: TextField(
          controller: controller,
          autofocus: true,
          onSubmitted: (_) => submit(),
          style: TextStyle(fontSize: 13.5, color: scheme.onSurface),
          decoration: githubInputDecoration(
            context,
            labelText: context.l10n.githubFilePathLabel,
            hintText: context.l10n.githubFilePathHint,
            errorText: valid ? null : error.value,
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.githubCancel),
        ),
        FilledButton(
          onPressed: submit,
          child: Text(context.l10n.githubCreateAction),
        ),
      ],
    );
  }
}

class _CommitsTab extends ConsumerWidget {
  const _CommitsTab({
    required this.repo,
    required this.branch,
    required this.onBranchChanged,
  });

  final GithubRepo repo;
  final String branch;
  final ValueChanged<String> onBranchChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<GithubBranch>> branches = ref.watch(
      githubBranchesProvider(repo.fullName),
    );
    final GithubCommitsRequest request = GithubCommitsRequest(
      fullName: repo.fullName,
      branch: branch,
    );
    final AsyncValue<List<GithubCommit>> commits = ref.watch(
      githubCommitsProvider(request),
    );

    return Column(
      children: <Widget>[
        Padding(
          padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 4.h),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.githubRecentCommits,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: context.colorScheme.onSurface,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              GithubBranchPicker(
                value: branch,
                branches: branches.value ?? const <GithubBranch>[],
                loading: branches.isLoading,
                onChanged: onBranchChanged,
              ),
            ],
          ),
        ),
        if (branches.hasError)
          _BranchErrorHint(
            message: l10n.githubBranchesFailed(
              githubFailureText(l10n, branches.error!),
            ),
            onRetry: () =>
                ref.invalidate(githubBranchesProvider(repo.fullName)),
          ),
        Expanded(
          child: commits.when(
            loading: () => const Loading(),
            error: (Object error, StackTrace stackTrace) => GithubErrorView(
              error: error,
              message: l10n.githubCommitsFailed(githubFailureText(l10n, error)),
              onRetry: () => ref.invalidate(githubCommitsProvider(request)),
            ),
            data: (List<GithubCommit> items) {
              if (items.isEmpty) {
                return Center(
                  child: Text(
                    l10n.githubNoCommits,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () async {
                  try {
                    final Future<List<GithubCommit>> next = ref.refresh(
                      githubCommitsProvider(request).future,
                    );
                    await next;
                  } catch (_) {
                    // 失败态由提交列表展示。
                  }
                },
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 30.h),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => Divider(
                    height: 1,
                    indent: 46.w,
                    endIndent: 6.w,
                    color: context.colorScheme.outline.withValues(alpha: 0.12),
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final GithubCommit commit = items[index];
                    return InkWell(
                      onTap: commit.htmlUrl.isEmpty
                          ? null
                          : () => unawaited(
                              openExternalLink(context, commit.htmlUrl),
                            ),
                      borderRadius: BorderRadius.circular(9.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 9.h,
                        ),
                        child: Row(
                          children: <Widget>[
                            GithubAvatar(
                              url: commit.authorAvatarUrl,
                              size: 28.w,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    commit.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: context.colorScheme.onSurface,
                                    ),
                                  ),
                                  SizedBox(height: 2.h),
                                  Text(
                                    '${commit.authorName.isEmpty ? commit.authorLogin : commit.authorName}'
                                    ' · ${formatGithubRelativeTime(context, commit.date)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.5.sp,
                                      color:
                                          context.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              commit.shortSha,
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontFamily: 'monospace',
                                color: context.colorScheme.onSurfaceVariant
                                    .withValues(alpha: 0.75),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
