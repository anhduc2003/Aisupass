import 'dart:async';

import 'package:Aisupass/common/widgets/loading.dart';
import 'package:Aisupass/core/constants/app_links.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/routes/app_route.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/features/github/domain/enums/github_repo_sort.dart';
import 'package:Aisupass/features/github/domain/enums/github_visibility.dart';
import 'package:Aisupass/features/github/domain/models/github_account.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_query.dart';
import 'package:Aisupass/features/github/domain/models/github_session.dart';
import 'package:Aisupass/features/github/presentation/providers/github_auth_provider.dart';
import 'package:Aisupass/features/github/presentation/providers/github_repo_providers.dart';
import 'package:Aisupass/features/github/presentation/utils/github_failure_text.dart';
import 'package:Aisupass/features/github/presentation/utils/github_links.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_avatar.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_error_view.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_form_field.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_repo_card.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_repo_sheets.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// GitHub 页：未连接时粘贴 token，连接后浏览、搜索与管理仓库。
class GithubPage extends HookConsumerWidget {
  const GithubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final bool isDesktop = isDesktopPlatform;
    final AsyncValue<GithubSession?> auth = ref.watch(githubAuthProvider);
    final GithubSession? session = auth.value;

    final ValueNotifier<String> search = useState<String>('');
    final ValueNotifier<GithubVisibility> visibility =
        useState<GithubVisibility>(GithubVisibility.all);
    final ValueNotifier<GithubRepoSort> sort = useState<GithubRepoSort>(
      GithubRepoSort.updated,
    );
    final ValueNotifier<Timer?> debounce = useState<Timer?>(null);

    useEffect(() {
      return () {
        debounce.value?.cancel();
      };
    }, const <Object?>[]);

    useEffect(() {
      if (session == null) {
        debounce.value?.cancel();
        search.value = '';
      }
      return null;
    }, <Object?>[session == null]);

    final GithubRepoQuery query = GithubRepoQuery(
      visibility: visibility.value,
      sort: sort.value,
      search: search.value,
    );
    final AsyncValue<GithubRepoFeed>? feed = session == null
        ? null
        : ref.watch(githubRepoFeedControllerProvider(query));

    void runSearch(String text) {
      debounce.value?.cancel();
      debounce.value = Timer(const Duration(milliseconds: 400), () {
        search.value = text.trim();
      });
    }

    Future<void> refresh() async {
      unawaited(
        ref.read(githubAuthProvider.notifier).refresh().catchError((_) {}),
      );
      try {
        final Future<GithubRepoFeed> next = ref.refresh(
          githubRepoFeedControllerProvider(query).future,
        );
        await next;
      } catch (_) {
        // 失败态由列表自己展示，刷新回调不再向上抛。
      }
    }

    Future<void> createRepo() async {
      final GithubRepo? repo = await showGithubCreateRepoSheet(context);
      if (repo == null || !context.mounted) return;
      unawaited(
        ref.read(githubAuthProvider.notifier).refresh().catchError((_) {}),
      );
      context.push(AppRoute.githubRepoPath(repo.fullName));
    }

    Future<void> signOut() async {
      await ref.read(githubAuthProvider.notifier).signOut();
      search.value = '';
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.githubTitle),
        actions: <Widget>[
          if (session != null) ...<Widget>[
            IconButton(
              onPressed: createRepo,
              icon: Icon(Icons.add_rounded, size: 23.sp),
              tooltip: l10n.githubCreateRepo,
            ),
            IconButton(
              onPressed: refresh,
              icon: Icon(Icons.refresh_rounded, size: 22.sp),
              tooltip: l10n.githubRefresh,
            ),
            PopupMenuButton<String>(
              tooltip: l10n.githubAccountTooltip,
              onSelected: (String value) {
                if (value == 'signOut') unawaited(signOut());
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'signOut',
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.logout_rounded,
                        size: 18.sp,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                      SizedBox(width: 10.w),
                      Text(
                        l10n.githubSignOut,
                        style: TextStyle(fontSize: 13.sp),
                      ),
                    ],
                  ),
                ),
              ],
              offset: const Offset(0, 44),
              child: Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: GithubAvatar(url: session.account.avatarUrl, size: 28.w),
              ),
            ),
          ],
        ],
      ),
      body: auth.when(
        loading: () => Loading(message: l10n.githubSigningIn),
        error: (Object error, StackTrace stackTrace) => Column(
          children: <Widget>[
            Expanded(
              child: GithubErrorView(
                error: error,
                onRetry: () => ref.invalidate(githubAuthProvider),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(bottom: 28.h),
              child: TextButton.icon(
                onPressed: () =>
                    ref.read(githubAuthProvider.notifier).signOut(),
                icon: const Icon(Icons.logout_rounded),
                label: Text(l10n.githubSignOut),
              ),
            ),
          ],
        ),
        data: (GithubSession? session) {
          if (session == null) {
            return const _GithubSignInView();
          }
          return _GithubRepoBrowser(
            session: session,
            query: query,
            feed: feed,
            onSearchChanged: runSearch,
            onSearchCleared: () {
              debounce.value?.cancel();
              search.value = '';
            },
            onSearchSubmitted: (String value) {
              debounce.value?.cancel();
              search.value = value.trim();
            },
            onVisibilityChanged: (GithubVisibility value) {
              visibility.value = value;
            },
            onSortChanged: (GithubRepoSort value) {
              sort.value = value;
            },
            onRefresh: refresh,
            onCreateRepo: createRepo,
            maxWidth: isDesktop ? 880 : double.infinity,
          );
        },
      ),
    );
  }
}

/// 未连接时的 token 输入页。
class _GithubSignInView extends HookConsumerWidget {
  const _GithubSignInView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextEditingController token = useTextEditingController();
    final ValueNotifier<bool> obscure = useState<bool>(true);
    final ValueNotifier<bool> busy = useState<bool>(false);
    final ValueNotifier<String?> error = useState<String?>(null);
    final ColorScheme scheme = context.colorScheme;
    final AppLocalizations l10n = context.l10n;

    Future<void> submit() async {
      if (busy.value) return;
      final String value = token.text.trim();
      if (value.isEmpty) {
        error.value = l10n.githubErrorUnauthorized;
        return;
      }
      busy.value = true;
      error.value = null;
      try {
        await ref.read(githubAuthProvider.notifier).signIn(value);
      } catch (failure) {
        if (!context.mounted) return;
        busy.value = false;
        error.value = l10n.githubSignInFailed(githubFailureText(l10n, failure));
      }
    }

    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 40.h),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 62.w,
                  height: 62.w,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      AppLinks.githubIconAsset,
                      width: 32.w,
                      height: 32.w,
                      colorFilter: ColorFilter.mode(
                        scheme.onSurface,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                l10n.githubSignInTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                l10n.githubSignInSubtitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5.sp,
                  height: 1.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 20.h),
              TextField(
                controller: token,
                obscureText: obscure.value,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => submit(),
                style: TextStyle(fontSize: 13.5.sp, color: scheme.onSurface),
                decoration: githubInputDecoration(
                  context,
                  labelText: l10n.githubTokenLabel,
                  hintText: l10n.githubTokenHint,
                  prefixIcon: Icon(Icons.key_rounded, size: 18.sp),
                  suffixIcon: IconButton(
                    tooltip: obscure.value
                        ? l10n.githubTokenVisible
                        : l10n.githubTokenHidden,
                    onPressed: () => obscure.value = !obscure.value,
                    icon: Icon(
                      obscure.value
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      size: 18.sp,
                    ),
                  ),
                ),
              ),
              if (error.value != null) ...<Widget>[
                SizedBox(height: 10.h),
                Text(
                  error.value!,
                  style: TextStyle(
                    fontSize: 12.sp,
                    height: 1.45,
                    color: scheme.error,
                  ),
                ),
              ],
              SizedBox(height: 14.h),
              FilledButton(
                onPressed: busy.value ? null : submit,
                style: FilledButton.styleFrom(
                  minimumSize: Size.fromHeight(46.h),
                ),
                child: busy.value
                    ? SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.githubSignInAction),
              ),
              SizedBox(height: 10.h),
              TextButton.icon(
                onPressed: () =>
                    openExternalLink(context, GithubLinks.newToken),
                icon: Icon(Icons.open_in_new_rounded, size: 16.sp),
                label: Text(l10n.githubCreateToken),
              ),
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  color: scheme.onSurface.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(
                    color: scheme.outline.withValues(alpha: 0.16),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.verified_user_rounded,
                          size: 16.sp,
                          color: scheme.primary,
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          l10n.githubTokenScopeTitle,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 7.h),
                    Text(
                      l10n.githubTokenScopeBody,
                      style: TextStyle(
                        fontSize: 11.5.sp,
                        height: 1.55,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(height: 7.h),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 13.sp,
                          color: scheme.onSurfaceVariant,
                        ),
                        SizedBox(width: 5.w),
                        Expanded(
                          child: Text(
                            l10n.githubTokenPrivacy,
                            style: TextStyle(
                              fontSize: 11.sp,
                              height: 1.5,
                              color: scheme.onSurfaceVariant.withValues(
                                alpha: 0.85,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 已连接后的仓库浏览区。
class _GithubRepoBrowser extends HookConsumerWidget {
  const _GithubRepoBrowser({
    required this.session,
    required this.query,
    required this.feed,
    required this.onSearchChanged,
    required this.onSearchCleared,
    required this.onSearchSubmitted,
    required this.onVisibilityChanged,
    required this.onSortChanged,
    required this.onRefresh,
    required this.onCreateRepo,
    required this.maxWidth,
  });

  final GithubSession session;
  final GithubRepoQuery query;
  final AsyncValue<GithubRepoFeed>? feed;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchCleared;
  final ValueChanged<String> onSearchSubmitted;
  final ValueChanged<GithubVisibility> onVisibilityChanged;
  final ValueChanged<GithubRepoSort> onSortChanged;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onCreateRepo;
  final double maxWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ScrollController controller = useScrollController();
    final GithubRepoFeed? current = feed?.value;

    useEffect(() {
      void listener() {
        if (!controller.hasClients) return;
        if (controller.position.extentAfter > 420) return;
        final GithubRepoFeed? value = feed?.value;
        if (value == null ||
            !value.hasMore ||
            value.loadingMore ||
            value.loadMoreError != null) {
          return;
        }
        ref.read(githubRepoFeedControllerProvider(query).notifier).loadMore();
      }

      controller.addListener(listener);
      return () => controller.removeListener(listener);
    }, <Object?>[feed?.value?.hasMore, feed?.value?.loadingMore, query]);

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            controller: controller,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: <Widget>[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _AccountCard(session: session),
                      SizedBox(height: 12.h),
                      _RepoSearchField(
                        onChanged: onSearchChanged,
                        onSubmitted: onSearchSubmitted,
                        onCleared: onSearchCleared,
                      ),
                      SizedBox(height: 10.h),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: <Widget>[
                                  _FilterChip(
                                    label: l10n.githubFilterAll,
                                    selected:
                                        query.visibility ==
                                        GithubVisibility.all,
                                    onTap: () => onVisibilityChanged(
                                      GithubVisibility.all,
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                  _FilterChip(
                                    label: l10n.githubFilterPublic,
                                    selected:
                                        query.visibility ==
                                        GithubVisibility.public,
                                    onTap: () => onVisibilityChanged(
                                      GithubVisibility.public,
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                  _FilterChip(
                                    label: l10n.githubFilterPrivate,
                                    selected:
                                        query.visibility ==
                                        GithubVisibility.private,
                                    onTap: () => onVisibilityChanged(
                                      GithubVisibility.private,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Search API 只支持按更新时间排序；搜索时隐藏排序，
                          // 避免展示一个不会生效的选项。
                          if (!query.isSearching) ...<Widget>[
                            SizedBox(width: 8.w),
                            _SortButton(
                              value: query.sort,
                              onChanged: onSortChanged,
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: 10.h),
                    ],
                  ),
                ),
              ),
              if (feed == null ||
                  (feed!.isLoading && !feed!.hasValue)) ...<Widget>[
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Loading(message: l10n.githubLoading),
                ),
              ] else if (feed!.hasError && !feed!.hasValue) ...<Widget>[
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: GithubErrorView(
                    error: feed!.error!,
                    onRetry: () =>
                        ref.invalidate(githubRepoFeedControllerProvider(query)),
                  ),
                ),
              ] else ...<Widget>[
                if (current == null || current.repos.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyRepos(
                      isSearching: query.isSearching,
                      onCreateRepo: query.isSearching ? null : onCreateRepo,
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    sliver: SliverList.builder(
                      itemCount: current.repos.length,
                      itemBuilder: (BuildContext context, int index) {
                        final GithubRepo repo = current.repos[index];
                        return Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: GithubRepoCard(
                            repo: repo,
                            onTap: () => context.push(
                              AppRoute.githubRepoPath(repo.fullName),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                SliverToBoxAdapter(
                  child: _FeedFooter(
                    feed: current,
                    onRetry: () => ref
                        .read(githubRepoFeedControllerProvider(query).notifier)
                        .loadMore(),
                  ),
                ),
              ],
              SliverToBoxAdapter(child: SizedBox(height: 40.h)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 搜索框单独成组件：每次输入只重建这个输入框，不带着整张仓库列表一起重建。
class _RepoSearchField extends HookWidget {
  const _RepoSearchField({
    required this.onChanged,
    required this.onSubmitted,
    required this.onCleared,
  });

  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onCleared;

  @override
  Widget build(BuildContext context) {
    final TextEditingController controller = useTextEditingController();
    final bool hasText = useListenable(controller).value.text.isNotEmpty;
    final ColorScheme scheme = context.colorScheme;

    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: TextStyle(fontSize: 13.5.sp, color: scheme.onSurface),
      decoration: githubInputDecoration(
        context,
        hintText: context.l10n.githubSearchHint,
        prefixIcon: Icon(Icons.search_rounded, size: 18.sp),
        suffixIcon: hasText
            ? IconButton(
                onPressed: () {
                  controller.clear();
                  onCleared();
                },
                icon: Icon(Icons.close_rounded, size: 17.sp),
              )
            : null,
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.session});

  final GithubSession session;

  @override
  Widget build(BuildContext context) {
    final GithubAccount account = session.account;
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;

    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 11.h, 12.w, 11.h),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: isDark ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: <Widget>[
          GithubAvatar(url: account.avatarUrl, size: 42.w),
          SizedBox(width: 11.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  account.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  '@${account.login}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(7.r),
            ),
            child: Text(
              context.l10n.githubRepositoryCount(account.repositoryCount),
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primary.withValues(alpha: 0.14)
                : scheme.onSurface.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(9.r),
            border: Border.all(
              color: selected
                  ? scheme.primary.withValues(alpha: 0.45)
                  : scheme.outline.withValues(alpha: 0.16),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5.sp,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _SortButton extends StatelessWidget {
  const _SortButton({required this.value, required this.onChanged});

  final GithubRepoSort value;
  final ValueChanged<GithubRepoSort> onChanged;

  String _label(BuildContext context) => switch (value) {
    GithubRepoSort.updated => context.l10n.githubSortUpdated,
    GithubRepoSort.fullName => context.l10n.githubSortName,
    GithubRepoSort.created => context.l10n.githubSortCreated,
  };

  IconData _icon() => switch (value) {
    GithubRepoSort.updated => Icons.schedule_rounded,
    GithubRepoSort.fullName => Icons.sort_by_alpha_rounded,
    GithubRepoSort.created => Icons.fiber_new_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return PopupMenuButton<GithubRepoSort>(
      tooltip: context.l10n.githubSortTooltip,
      onSelected: onChanged,
      position: PopupMenuPosition.under,
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.24)),
      ),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<GithubRepoSort>>[
        for (final GithubRepoSort item in GithubRepoSort.values)
          PopupMenuItem<GithubRepoSort>(
            value: item,
            height: 38.h,
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 20.w,
                  child: item == value
                      ? Icon(
                          Icons.check_rounded,
                          size: 15.sp,
                          color: scheme.primary,
                        )
                      : null,
                ),
                Text(switch (item) {
                  GithubRepoSort.updated => context.l10n.githubSortUpdated,
                  GithubRepoSort.fullName => context.l10n.githubSortName,
                  GithubRepoSort.created => context.l10n.githubSortCreated,
                }, style: TextStyle(fontSize: 12.5.sp)),
              ],
            ),
          ),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: scheme.onSurface.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(9.r),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.16)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(_icon(), size: 14.sp, color: scheme.onSurfaceVariant),
            SizedBox(width: 4.w),
            Text(
              _label(context),
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
            Icon(
              Icons.arrow_drop_down_rounded,
              size: 16.sp,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyRepos extends StatelessWidget {
  const _EmptyRepos({required this.isSearching, this.onCreateRepo});

  final bool isSearching;
  final Future<void> Function()? onCreateRepo;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              isSearching
                  ? Icons.search_off_rounded
                  : Icons.folder_open_rounded,
              size: 40.sp,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
            SizedBox(height: 12.h),
            Text(
              isSearching
                  ? context.l10n.githubNoReposMatch
                  : context.l10n.githubNoRepos,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp,
                height: 1.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (onCreateRepo != null) ...<Widget>[
              SizedBox(height: 12.h),
              FilledButton.tonalIcon(
                onPressed: onCreateRepo,
                icon: const Icon(Icons.add_rounded),
                label: Text(context.l10n.githubCreateRepo),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FeedFooter extends StatelessWidget {
  const _FeedFooter({required this.feed, required this.onRetry});

  final GithubRepoFeed? feed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final GithubRepoFeed? value = feed;
    if (value == null) return const SizedBox.shrink();
    if (value.loadingMore) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 14.h),
        child: Center(
          child: SizedBox(
            width: 20.w,
            height: 20.w,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (value.loadMoreError != null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Center(
          child: TextButton.icon(
            onPressed: onRetry,
            icon: Icon(Icons.refresh_rounded, size: 16.sp),
            label: Text(context.l10n.githubLoadMoreFailed),
          ),
        ),
      );
    }
    return const SizedBox(height: 8);
  }
}
