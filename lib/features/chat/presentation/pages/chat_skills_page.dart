import 'dart:convert';
import 'dart:io';

import 'package:Aisupass/common/widgets/loading.dart';
import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_skill_remote_datasource.dart';
import 'package:Aisupass/features/chat/domain/constants/builtin_skills.dart';
import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 技能与文档页。
///
/// 内置技能开箱可用，也可以导入本地 `.md` 或 GitHub 原始链接。启用中的
/// 条目会拼进每一轮对话的系统提示词，因此这里把字符数直接摆出来，
/// 让用户看得见上下文成本。
class ChatSkillsPage extends ConsumerWidget {
  const ChatSkillsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final bool isDesktop = isDesktopPlatform;
    final AsyncValue<ChatSkillsState> async = ref.watch(chatSkillsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chatSkillsTitle),
        actions: <Widget>[
          IconButton(
            onPressed: () => _openAddSheet(context, ref),
            icon: Icon(Icons.add_rounded, size: 22.sp),
            tooltip: l10n.chatSkillsAdd,
          ),
          SizedBox(width: 6.w),
        ],
      ),
      body: async.when(
        loading: () => const Loading(),
        error: (Object error, StackTrace stackTrace) => Center(
          child: Text(
            l10n.chatSkillsLoadFailed('$error'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5.sp, height: 1.5),
          ),
        ),
        data: (ChatSkillsState state) {
          final int activeCount = state.activeSkills.length;
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 760 : double.infinity,
              ),
              child: ListView(
                padding: isDesktop
                    ? const EdgeInsets.fromLTRB(28, 16, 28, 28)
                    : EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 96.h),
                children: <Widget>[
                  _MasterCard(
                    enabled: state.enabled,
                    activeCount: activeCount,
                    activeChars: state.activeChars,
                    onChanged: (bool value) =>
                        ref.read(chatSkillsProvider.notifier).setEnabled(value),
                  ),
                  SizedBox(height: 18.h),
                  _SectionLabel(
                    label: l10n.chatSkillsSection,
                    count: state.skills.length,
                  ),
                  SizedBox(height: 10.h),
                  if (state.skills.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 18.h,
                      ),
                      child: Text(
                        l10n.chatSkillsEmpty,
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          height: 1.5,
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  else
                    for (
                      int index = 0;
                      index < state.skills.length;
                      index++
                    ) ...<Widget>[
                      if (index > 0) SizedBox(height: 10.h),
                      _SkillCard(
                        skill: state.skills[index],
                        onToggle: (bool value) => ref
                            .read(chatSkillsProvider.notifier)
                            .setSkillEnabled(state.skills[index].id, value),
                        onOpen: () =>
                            _openSkillSheet(context, state.skills[index]),
                      ),
                    ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 总开关卡片：说明这些内容会进系统提示词，并给出实时成本。
class _MasterCard extends StatelessWidget {
  const _MasterCard({
    required this.enabled,
    required this.activeCount,
    required this.activeChars,
    required this.onChanged,
  });

  final bool enabled;
  final int activeCount;
  final int activeChars;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;

    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 8.w, 12.h),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: isDark ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.20)),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.psychology_alt_rounded,
            size: 22.sp,
            color: scheme.primary,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.chatSkillsEnabledSwitch,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  enabled
                      ? l10n.chatSkillsSummary(
                          activeCount,
                          _formatSize(activeChars),
                        )
                      : l10n.chatSkillsDisabledHint,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    height: 1.4,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: enabled, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// 分组小标题 + 数量角标，与配置列表页保持同一套写法。
class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Padding(
      padding: EdgeInsets.only(left: 4.w),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: context.textTheme.labelSmall?.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.72),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(6.r),
            ),
            child: Text(
              '$count',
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

/// 单条技能卡片：图标、名称、类型与大小，右侧开关。
class _SkillCard extends StatelessWidget {
  const _SkillCard({
    required this.skill,
    required this.onToggle,
    required this.onOpen,
  });

  final ChatSkill skill;
  final ValueChanged<bool> onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;
    final String size = _formatSize(skill.content.trim().length);

    return Container(
      decoration: BoxDecoration(
        color: scheme.outline.withValues(alpha: isDark ? 0.30 : 0.14),
        borderRadius: BorderRadius.circular(17.r),
      ),
      padding: const EdgeInsets.all(1),
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 10.h, 6.w, 10.h),
            child: Row(
              children: <Widget>[
                Icon(
                  skill.isDocument
                      ? Icons.description_rounded
                      : Icons.auto_stories_rounded,
                  size: 20.sp,
                  color: skill.enabled
                      ? scheme.primary
                      : scheme.onSurfaceVariant.withValues(alpha: 0.6),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        skill.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          color: skill.enabled
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        l10n.chatSkillsMeta(_kindLabel(l10n, skill.kind), size),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(value: skill.enabled, onChanged: onToggle),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 技能详情弹层：看全文，也可以直接删掉。
Future<void> _openSkillSheet(BuildContext context, ChatSkill skill) {
  final AppLocalizations l10n = context.l10n;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final ColorScheme scheme = sheetContext.colorScheme;
      return Consumer(
        builder: (BuildContext context, WidgetRef ref, Widget? child) =>
            Container(
              height: MediaQuery.sizeOf(context).height * 0.82,
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
                border: Border.all(
                  color: scheme.outline.withValues(alpha: 0.18),
                ),
              ),
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: EdgeInsets.fromLTRB(18.w, 14.h, 10.w, 6.h),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                skill.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                l10n.chatSkillsMeta(
                                  _kindLabel(l10n, skill.kind),
                                  _formatSize(skill.content.trim().length),
                                ),
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.chatSkillsDelete,
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 20.sp,
                            color: scheme.error,
                          ),
                          onPressed: () async {
                            await ref
                                .read(chatSkillsProvider.notifier)
                                .remove(skill.id);
                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                            ToastMessage.success(l10n.chatSkillsDeleted);
                          },
                        ),
                      ],
                    ),
                  ),
                  Divider(
                    height: 1,
                    color: scheme.outline.withValues(alpha: 0.14),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(18.w, 12.h, 18.w, 18.h),
                      child: SelectableText(
                        skill.content.trim(),
                        style: TextStyle(
                          fontSize: 12.5.sp,
                          height: 1.55,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
      );
    },
  );
}

/// 添加入口：内置 / 本地文件 / 链接，三条路都给出来。
Future<void> _openAddSheet(BuildContext context, WidgetRef ref) {
  final AppLocalizations l10n = context.l10n;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final ColorScheme scheme = sheetContext.colorScheme;
      return Container(
        padding: EdgeInsets.fromLTRB(16.w, 14.h, 16.w, 20.h),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.18)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 36.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: scheme.outline.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 14.h),
            _AddTile(
              icon: Icons.library_add_check_rounded,
              title: l10n.chatSkillsAddBuiltin,
              subtitle: l10n.chatSkillsAddBuiltinHint,
              onTap: () {
                Navigator.of(sheetContext).pop();
                _openBuiltinSheet(context);
              },
            ),
            _AddTile(
              icon: Icons.file_open_rounded,
              title: l10n.chatSkillsAddFile,
              subtitle: l10n.chatSkillsAddFileHint,
              onTap: () {
                Navigator.of(sheetContext).pop();
                _importFiles(context, ref);
              },
            ),
            _AddTile(
              icon: Icons.link_rounded,
              title: l10n.chatSkillsAddLink,
              subtitle: l10n.chatSkillsAddLinkHint,
              onTap: () {
                Navigator.of(sheetContext).pop();
                _importFromLink(context, ref);
              },
            ),
          ],
        ),
      );
    },
  );
}

class _AddTile extends StatelessWidget {
  const _AddTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 12.h),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 21.sp, color: scheme.primary),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.sp,
                      height: 1.35,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 内置技能目录：已经加过的置灰。
Future<void> _openBuiltinSheet(BuildContext context) {
  final AppLocalizations l10n = context.l10n;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final ColorScheme scheme = sheetContext.colorScheme;
      return Consumer(
        builder: (BuildContext context, WidgetRef ref, Widget? child) {
          final ChatSkillsState? skills = ref.watch(chatSkillsProvider).value;
          final Set<String> added = <String>{
            for (final ChatSkill item in skills?.skills ?? const <ChatSkill>[])
              item.id,
          };

          return Container(
            height: MediaQuery.sizeOf(context).height * 0.7,
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
              border: Border.all(color: scheme.outline.withValues(alpha: 0.18)),
            ),
            child: Column(
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 8.h),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          l10n.chatSkillsAddBuiltin,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(10.w, 0, 10.w, 20.h),
                    children: <Widget>[
                      for (final ChatSkill item in builtinChatSkills)
                        ListTile(
                          leading: Icon(
                            Icons.auto_stories_rounded,
                            size: 20.sp,
                            color: added.contains(item.id)
                                ? scheme.onSurfaceVariant
                                : scheme.primary,
                          ),
                          title: Text(
                            item.name,
                            style: TextStyle(fontSize: 13.5.sp),
                          ),
                          subtitle: Text(
                            _formatSize(item.content.trim().length),
                            style: TextStyle(fontSize: 11.sp),
                          ),
                          trailing: added.contains(item.id)
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 18.sp,
                                  color: scheme.onSurfaceVariant,
                                )
                              : Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 20.sp,
                                  color: scheme.primary,
                                ),
                          onTap: added.contains(item.id)
                              ? null
                              : () async {
                                  await ref
                                      .read(chatSkillsProvider.notifier)
                                      .addBuiltin(item.id);
                                  if (!context.mounted) return;
                                  ToastMessage.success(
                                    l10n.chatSkillsBuiltinAdded,
                                  );
                                },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// 导入本地 `.md`：允许多选，每个文件一条记录。
Future<void> _importFiles(BuildContext context, WidgetRef ref) async {
  final AppLocalizations l10n = context.l10n;

  final FilePickerResult? picked = await FilePicker.pickFiles(
    type: FileType.custom,
    allowedExtensions: <String>['md', 'markdown', 'txt'],
    allowMultiple: true,
  );
  if (picked == null || picked.files.isEmpty) return;

  int added = 0;
  for (final PlatformFile file in picked.files) {
    // 按 UTF-8 最坏情况先卡体积：几十 MB 的日志读进内存再拒绝没有意义。
    if (file.size > maxChatSkillChars * 4) {
      if (context.mounted) {
        ToastMessage.error(
          _describeFailure(l10n, ChatSkillAddFailure.tooLarge),
        );
      }
      continue;
    }
    final String? content = await _readTextFile(file);
    if (content == null) {
      if (context.mounted) {
        ToastMessage.error(l10n.chatSkillsFileFailed(file.name));
      }
      continue;
    }
    final ChatSkillAddFailure? failure = await ref
        .read(chatSkillsProvider.notifier)
        .add(
          ChatSkill(
            id: newChatSkillId(),
            name: _nameFromFileName(file.name),
            content: content,
            kind: ChatSkillKind.document,
            source: file.name,
          ),
        );
    if (failure == null) {
      added++;
    } else if (context.mounted) {
      ToastMessage.error(_describeFailure(l10n, failure));
    }
  }

  if (added > 0 && context.mounted) {
    ToastMessage.success(l10n.chatSkillsImportSuccess(added));
  }
}

/// 从链接导入：GitHub 页面地址会被换成 raw 地址后再抓。
Future<void> _importFromLink(BuildContext context, WidgetRef ref) async {
  final AppLocalizations l10n = context.l10n;
  final TextEditingController controller = TextEditingController();
  final String? url = await showDialog<String>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      title: Text(l10n.chatSkillsAddLink),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(
          labelText: l10n.chatSkillsAddLinkField,
          hintText: l10n.chatSkillsAddLinkHint,
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.aiCancel),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(dialogContext).pop(controller.text.trim()),
          child: Text(l10n.chatSkillsAddLinkAction),
        ),
      ],
    ),
  );
  controller.dispose();
  if (url == null || url.isEmpty || !context.mounted) return;

  try {
    final ChatSkillFetchResult result = await ref
        .read(chatSkillRemoteProvider)
        .fetch(url);
    final ChatSkillAddFailure? failure = await ref
        .read(chatSkillsProvider.notifier)
        .add(
          ChatSkill(
            id: newChatSkillId(),
            name: result.name,
            content: result.content,
            kind: ChatSkillKind.document,
            source: result.url,
          ),
        );
    if (!context.mounted) return;
    if (failure != null) {
      ToastMessage.error(_describeFailure(l10n, failure));
      return;
    }
    ToastMessage.success(l10n.chatSkillsImportSuccess(1));
  } on ArgumentError {
    if (context.mounted) ToastMessage.error(l10n.chatSkillsLinkInvalid);
  } on DioException catch (error) {
    if (context.mounted) {
      ToastMessage.error(l10n.chatSkillsLinkFailed(error.message ?? ''));
    }
  }
}

/// 读文本文件：按路径逐字节读，避免把整个文件先复制进内存。
Future<String?> _readTextFile(PlatformFile file) async {
  try {
    final String path = file.path ?? '';
    if (path.isNotEmpty) {
      final File local = File(path);
      return await local.readAsString();
    }
    final List<int>? bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) return null;
    return utf8.decode(bytes, allowMalformed: true);
  } catch (_) {
    return null;
  }
}

String _nameFromFileName(String name) {
  final int dot = name.lastIndexOf('.');
  final String base = dot > 0 ? name.substring(0, dot) : name;
  return base.trim().isEmpty ? name : base.trim();
}

String _kindLabel(AppLocalizations l10n, ChatSkillKind kind) =>
    kind == ChatSkillKind.document
    ? l10n.chatSkillKindDocument
    : l10n.chatSkillKindSkill;

/// 字符数转人类可读体积；KB 在三个语言里都通用，不再单独翻译。
String _formatSize(int chars) {
  if (chars < 1024) return '$chars B';
  final double kb = chars / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  return '${(kb / 1024).toStringAsFixed(1)} MB';
}

String _describeFailure(AppLocalizations l10n, ChatSkillAddFailure failure) =>
    switch (failure) {
      ChatSkillAddFailure.emptyContent => l10n.chatSkillsEmptyContent,
      ChatSkillAddFailure.tooLarge => l10n.chatSkillsTooLarge(
        maxChatSkillChars ~/ 1024,
      ),
      ChatSkillAddFailure.tooMany => l10n.chatSkillsTooMany(maxChatSkillCount),
    };
