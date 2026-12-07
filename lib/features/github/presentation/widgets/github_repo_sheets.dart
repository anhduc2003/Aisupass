import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/domain/models/github_repo_draft.dart';
import 'package:Aisupass/features/github/domain/utils/github_rules.dart';
import 'package:Aisupass/features/github/presentation/providers/github_actions_provider.dart';
import 'package:Aisupass/features/github/presentation/utils/github_failure_text.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 新建仓库底部表单；成功后返回新仓库。
Future<GithubRepo?> showGithubCreateRepoSheet(BuildContext context) {
  return showModalBottomSheet<GithubRepo>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) => const _CreateRepoSheet(),
  );
}

/// 编辑仓库信息底部表单；成功后返回更新后的仓库。
Future<GithubRepo?> showGithubEditRepoSheet(
  BuildContext context,
  GithubRepo repo,
) {
  return showModalBottomSheet<GithubRepo>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) => _EditRepoSheet(repo: repo),
  );
}

/// 删除仓库确认框；只有输入完整仓库名才能继续，成功返回 true。
Future<bool> showGithubDeleteRepoDialog(
  BuildContext context,
  GithubRepo repo,
) async {
  final bool? deleted = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) => _DeleteRepoDialog(repo: repo),
  );
  return deleted ?? false;
}

class _SheetShell extends StatelessWidget {
  const _SheetShell({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
          ),
          padding: EdgeInsets.fromLTRB(
            18.w,
            14.h,
            18.w,
            18.h + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                  title,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                SizedBox(height: 14.h),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateRepoSheet extends HookConsumerWidget {
  const _CreateRepoSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextEditingController name = useTextEditingController();
    final TextEditingController description = useTextEditingController();
    final ValueNotifier<bool> isPrivate = useState<bool>(false);
    final ValueNotifier<bool> autoInit = useState<bool>(true);
    final ValueNotifier<bool> busy = useState<bool>(false);
    final ValueNotifier<String?> error = useState<String?>(null);
    final ValueNotifier<bool> nameTouched = useState<bool>(false);
    final ColorScheme scheme = context.colorScheme;
    final String nameText = useListenable(name).value.text;
    final bool nameValid = isValidGithubRepoName(nameText);

    Future<void> submit() async {
      if (busy.value) return;
      nameTouched.value = true;
      if (!nameValid) return;

      busy.value = true;
      error.value = null;
      try {
        final GithubRepo repo = await ref
            .read(githubRepoActionsProvider)
            .createRepo(
              GithubRepoDraft(
                name: name.text.trim(),
                description: description.text.trim(),
                isPrivate: isPrivate.value,
                autoInit: autoInit.value,
              ),
            );
        if (!context.mounted) return;
        ToastMessage.success(context.l10n.githubRepoCreated(repo.name));
        Navigator.of(context).pop(repo);
      } catch (failure) {
        if (!context.mounted) return;
        busy.value = false;
        error.value = context.l10n.githubCreateRepoFailed(
          githubFailureText(context.l10n, failure),
        );
      }
    }

    return _SheetShell(
      title: context.l10n.githubCreateRepo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextField(
            controller: name,
            autofocus: true,
            textInputAction: TextInputAction.next,
            onChanged: (_) => nameTouched.value = true,
            style: TextStyle(fontSize: 14.sp, color: scheme.onSurface),
            decoration: githubInputDecoration(
              context,
              labelText: context.l10n.githubRepoNameLabel,
              hintText: context.l10n.githubRepoNameHint,
              errorText: nameTouched.value && !nameValid
                  ? context.l10n.githubRepoNameInvalid
                  : null,
            ),
          ),
          SizedBox(height: 12.h),
          TextField(
            controller: description,
            maxLines: 3,
            minLines: 1,
            style: TextStyle(fontSize: 14.sp, color: scheme.onSurface),
            decoration: githubInputDecoration(
              context,
              labelText: context.l10n.githubRepoDescriptionLabel,
              hintText: '',
            ),
          ),
          SizedBox(height: 6.h),
          SwitchListTile.adaptive(
            value: isPrivate.value,
            onChanged: (bool value) => isPrivate.value = value,
            contentPadding: EdgeInsets.zero,
            title: Text(
              context.l10n.githubRepoPrivateLabel,
              style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              context.l10n.githubRepoPrivateHint,
              style: TextStyle(
                fontSize: 11.5.sp,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          SwitchListTile.adaptive(
            value: autoInit.value,
            onChanged: (bool value) => autoInit.value = value,
            contentPadding: EdgeInsets.zero,
            title: Text(
              context.l10n.githubRepoAutoInitLabel,
              style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w600),
            ),
          ),
          if (error.value != null) ...<Widget>[
            SizedBox(height: 4.h),
            Text(
              error.value!,
              style: TextStyle(fontSize: 12.sp, color: scheme.error),
            ),
          ],
          SizedBox(height: 10.h),
          FilledButton(
            onPressed: busy.value ? null : submit,
            style: FilledButton.styleFrom(minimumSize: Size.fromHeight(46.h)),
            child: busy.value
                ? SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(context.l10n.githubCreateAction),
          ),
        ],
      ),
    );
  }
}

class _EditRepoSheet extends HookConsumerWidget {
  const _EditRepoSheet({required this.repo});

  final GithubRepo repo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextEditingController description = useTextEditingController(
      text: repo.description,
    );
    final TextEditingController homepage = useTextEditingController(
      text: repo.homepage,
    );
    final ValueNotifier<bool> isPrivate = useState<bool>(repo.isPrivate);
    final ValueNotifier<bool> archived = useState<bool>(repo.isArchived);
    final ValueNotifier<bool> busy = useState<bool>(false);
    final ValueNotifier<String?> error = useState<String?>(null);
    final ColorScheme scheme = context.colorScheme;

    Future<void> submit() async {
      if (busy.value) return;
      busy.value = true;
      error.value = null;
      try {
        final GithubRepo updated = await ref
            .read(githubRepoActionsProvider)
            .updateRepo(
              fullName: repo.fullName,
              update: GithubRepoUpdate(
                description: description.text.trim(),
                homepage: homepage.text.trim(),
                isPrivate: isPrivate.value,
                archived: archived.value,
              ),
            );
        if (!context.mounted) return;
        ToastMessage.success(context.l10n.githubSaved);
        Navigator.of(context).pop(updated);
      } catch (failure) {
        if (!context.mounted) return;
        busy.value = false;
        error.value = context.l10n.githubSaveFailed(
          githubFailureText(context.l10n, failure),
        );
      }
    }

    return _SheetShell(
      title: context.l10n.githubEditRepoTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextField(
            controller: description,
            maxLines: 3,
            minLines: 1,
            style: TextStyle(fontSize: 14.sp, color: scheme.onSurface),
            decoration: githubInputDecoration(
              context,
              labelText: context.l10n.githubRepoDescriptionLabel,
              hintText: '',
            ),
          ),
          SizedBox(height: 12.h),
          TextField(
            controller: homepage,
            keyboardType: TextInputType.url,
            style: TextStyle(fontSize: 14.sp, color: scheme.onSurface),
            decoration: githubInputDecoration(
              context,
              labelText: context.l10n.githubRepoHomepageLabel,
              hintText: 'https://',
            ),
          ),
          SizedBox(height: 6.h),
          SwitchListTile.adaptive(
            value: isPrivate.value,
            onChanged: (bool value) => isPrivate.value = value,
            contentPadding: EdgeInsets.zero,
            title: Text(
              context.l10n.githubRepoPrivateLabel,
              style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              context.l10n.githubRepoPrivateHint,
              style: TextStyle(
                fontSize: 11.5.sp,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          SwitchListTile.adaptive(
            value: archived.value,
            onChanged: (bool value) => archived.value = value,
            contentPadding: EdgeInsets.zero,
            title: Text(
              context.l10n.githubArchivedLabel,
              style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              context.l10n.githubArchivedHint,
              style: TextStyle(
                fontSize: 11.5.sp,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          if (error.value != null) ...<Widget>[
            SizedBox(height: 4.h),
            Text(
              error.value!,
              style: TextStyle(fontSize: 12.sp, color: scheme.error),
            ),
          ],
          SizedBox(height: 10.h),
          FilledButton(
            onPressed: busy.value ? null : submit,
            style: FilledButton.styleFrom(minimumSize: Size.fromHeight(46.h)),
            child: busy.value
                ? SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(context.l10n.githubSave),
          ),
        ],
      ),
    );
  }
}

class _DeleteRepoDialog extends HookConsumerWidget {
  const _DeleteRepoDialog({required this.repo});

  final GithubRepo repo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextEditingController confirm = useTextEditingController();
    final ValueNotifier<bool> busy = useState<bool>(false);
    final ValueNotifier<String?> error = useState<String?>(null);
    final ColorScheme scheme = context.colorScheme;
    final bool matches = useListenable(confirm).value.text.trim() == repo.name;

    Future<void> submit() async {
      if (!matches || busy.value) return;
      busy.value = true;
      error.value = null;
      try {
        await ref.read(githubRepoActionsProvider).deleteRepo(repo.fullName);
        if (!context.mounted) return;
        ToastMessage.success(context.l10n.githubRepoDeleted);
        Navigator.of(context).pop(true);
      } catch (failure) {
        if (!context.mounted) return;
        busy.value = false;
        error.value = context.l10n.githubDeleteRepoFailed(
          githubFailureText(context.l10n, failure),
        );
      }
    }

    return AlertDialog(
      title: Text(context.l10n.githubDeleteRepoTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              context.l10n.githubDeleteRepoBody(repo.fullName),
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: confirm,
              autofocus: true,
              style: TextStyle(fontSize: 13.5, color: scheme.onSurface),
              decoration: githubInputDecoration(
                context,
                labelText: context.l10n.githubDeleteRepoConfirmLabel(repo.name),
                hintText: repo.name,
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
          onPressed: matches && !busy.value ? submit : null,
          child: busy.value
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(context.l10n.githubDeleteAction),
        ),
      ],
    );
  }
}
