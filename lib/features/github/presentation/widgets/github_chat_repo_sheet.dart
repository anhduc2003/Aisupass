import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/routes/app_route.dart';
import 'package:Aisupass/features/github/domain/models/github_chat_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_session.dart';
import 'package:Aisupass/features/github/presentation/providers/github_auth_provider.dart';
import 'package:Aisupass/features/github/presentation/providers/github_chat_provider.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 输入栏的仓库选择器：选中后 AI 工具默认读写这个仓库。
Future<void> showGithubChatRepoSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) => const _ChatRepoSheet(),
  );
}

class _ChatRepoSheet extends HookConsumerWidget {
  const _ChatRepoSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final ValueNotifier<String> search = useState<String>('');
    final GithubSession? session = ref.watch(githubAuthProvider).value;
    final AsyncValue<List<GithubRepo>> repos = ref.watch(
      githubChatReposProvider,
    );
    final GithubChatRepo? selected = ref
        .watch(githubChatRepoSelectionProvider)
        .value;
    final String query = search.value.trim().toLowerCase();

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.72,
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
          ),
          padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 14.h),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 38.w,
                    height: 3.5.h,
                    margin: EdgeInsets.only(bottom: 12.h),
                    decoration: BoxDecoration(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                ),
                Text(
                  l10n.githubChatSheetTitle,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                SizedBox(height: 10.h),
                if (session == null)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.login_rounded,
                          size: 34.sp,
                          color: scheme.onSurfaceVariant,
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          l10n.githubChatSignInHint,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5.sp,
                            height: 1.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        SizedBox(height: 12.h),
                        FilledButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                            context.push(AppRoute.github);
                          },
                          child: Text(l10n.githubChatSignIn),
                        ),
                      ],
                    ),
                  )
                else ...<Widget>[
                  TextField(
                    onChanged: (String value) => search.value = value,
                    decoration: InputDecoration(
                      hintText: l10n.githubChatSearch,
                      prefixIcon: Icon(Icons.search_rounded, size: 19.sp),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Expanded(
                    child: repos.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (Object error, StackTrace stackTrace) => Center(
                        child: Text(
                          l10n.githubChatReposFailed,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12.sp),
                        ),
                      ),
                      data: (List<GithubRepo> items) {
                        final List<GithubRepo> filtered = query.isEmpty
                            ? items
                            : items
                                  .where(
                                    (GithubRepo repo) => repo.fullName
                                        .toLowerCase()
                                        .contains(query),
                                  )
                                  .toList(growable: false);
                        if (filtered.isEmpty) {
                          return Center(
                            child: Text(
                              l10n.githubChatNoRepos,
                              style: TextStyle(fontSize: 12.sp),
                            ),
                          );
                        }
                        return ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (BuildContext context, int index) {
                            final GithubRepo repo = filtered[index];
                            final bool isSelected =
                                selected?.fullName == repo.fullName;
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                repo.isPrivate
                                    ? Icons.lock_outline_rounded
                                    : Icons.folder_open_rounded,
                                size: 20.sp,
                              ),
                              title: Text(
                                repo.fullName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                              subtitle: Text(
                                repo.description.isEmpty
                                    ? repo.defaultBranch
                                    : repo.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 11.sp),
                              ),
                              trailing: isSelected
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 20.sp,
                                      color: scheme.primary,
                                    )
                                  : null,
                              onTap: () async {
                                await ref
                                    .read(
                                      githubChatRepoSelectionProvider.notifier,
                                    )
                                    .select(GithubChatRepo.fromRepo(repo));
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                }
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                  if (selected != null)
                    TextButton.icon(
                      onPressed: () async {
                        await ref
                            .read(githubChatRepoSelectionProvider.notifier)
                            .select(null);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                      icon: Icon(Icons.close_rounded, size: 17.sp),
                      label: Text(l10n.githubChatClear),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
