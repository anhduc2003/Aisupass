import 'dart:convert';
import 'dart:io';

import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_skill_remote_datasource.dart';
import 'package:Aisupass/features/chat/domain/constants/builtin_agents.dart';
import 'package:Aisupass/features/chat/domain/constants/builtin_skills.dart';
import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 技能与 Agent 共用的添加入口：内置目录、本地 `.md`、GitHub 链接。
///
/// 两条路径只差 [kind]：导入的技能进技能列表，导入的 Agent 进 Agent 列表。
Future<void> openKnowledgeAddSheet(
  BuildContext context,
  WidgetRef ref, {
  required ChatSkillKind kind,
}) {
  final AppLocalizations l10n = context.l10n;
  final bool isAgent = kind == ChatSkillKind.agent;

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
              title: isAgent
                  ? l10n.chatAgentsAddBuiltin
                  : l10n.chatSkillsAddBuiltin,
              subtitle: isAgent
                  ? l10n.chatAgentsAddBuiltinHint
                  : l10n.chatSkillsAddBuiltinHint,
              onTap: () {
                Navigator.of(sheetContext).pop();
                openBuiltinKnowledgeSheet(
                  context,
                  ref,
                  kind: kind,
                  title: isAgent
                      ? l10n.chatAgentsAddBuiltin
                      : l10n.chatSkillsAddBuiltin,
                );
              },
            ),
            _AddTile(
              icon: Icons.file_open_rounded,
              title: l10n.chatSkillsAddFile,
              subtitle: l10n.chatSkillsAddFileHint,
              onTap: () {
                Navigator.of(sheetContext).pop();
                importKnowledgeFiles(context, ref, kind: kind);
              },
            ),
            _AddTile(
              icon: Icons.link_rounded,
              title: l10n.chatSkillsAddLink,
              subtitle: l10n.chatSkillsAddLinkHint,
              onTap: () {
                Navigator.of(sheetContext).pop();
                importKnowledgeLink(context, ref, kind: kind);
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

/// 内置目录弹层：已经加过的条目置灰。
Future<void> openBuiltinKnowledgeSheet(
  BuildContext context,
  WidgetRef ref, {
  required ChatSkillKind kind,
  required String title,
}) {
  final AppLocalizations l10n = context.l10n;
  final List<ChatSkill> catalog = kind == ChatSkillKind.agent
      ? builtinChatAgents
      : builtinChatSkills;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final ColorScheme scheme = sheetContext.colorScheme;
      return Consumer(
        builder: (BuildContext context, WidgetRef ref, Widget? child) {
          final ChatSkillsState? state = ref.watch(chatSkillsProvider).value;
          final Set<String> added = <String>{
            for (final ChatSkill item in state?.skills ?? const <ChatSkill>[])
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
                          title,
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
                      for (final ChatSkill item in catalog)
                        ListTile(
                          leading: Icon(
                            kind == ChatSkillKind.agent
                                ? Icons.smart_toy_outlined
                                : Icons.auto_stories_rounded,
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
                            formatKnowledgeSize(item.content.trim().length),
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
Future<void> importKnowledgeFiles(
  BuildContext context,
  WidgetRef ref, {
  required ChatSkillKind kind,
}) async {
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
          describeKnowledgeFailure(l10n, ChatSkillAddFailure.tooLarge),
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
            name: nameFromFileName(file.name),
            content: content,
            kind: kind,
            source: file.name,
          ),
        );
    if (failure == null) {
      added++;
    } else if (context.mounted) {
      ToastMessage.error(describeKnowledgeFailure(l10n, failure));
    }
  }

  if (added > 0 && context.mounted) {
    ToastMessage.success(l10n.chatSkillsImportSuccess(added));
  }
}

/// 从链接导入：GitHub 页面地址会被换成 raw 地址后再抓。
Future<void> importKnowledgeLink(
  BuildContext context,
  WidgetRef ref, {
  required ChatSkillKind kind,
}) async {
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
            kind: kind,
            source: result.url,
          ),
        );
    if (!context.mounted) return;
    if (failure != null) {
      ToastMessage.error(describeKnowledgeFailure(l10n, failure));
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

/// 文件名去掉扩展名作为条目名。
String nameFromFileName(String name) {
  final int dot = name.lastIndexOf('.');
  final String base = dot > 0 ? name.substring(0, dot) : name;
  return base.trim().isEmpty ? name : base.trim();
}

/// 条目类型展示名。
String knowledgeKindLabel(AppLocalizations l10n, ChatSkillKind kind) =>
    switch (kind) {
      ChatSkillKind.document => l10n.chatSkillKindDocument,
      ChatSkillKind.agent => l10n.chatSkillKindAgent,
      ChatSkillKind.skill => l10n.chatSkillKindSkill,
    };

/// 字符数转人类可读体积；KB 在三个语言里都通用，不再单独翻译。
String formatKnowledgeSize(int chars) {
  if (chars < 1024) return '$chars B';
  final double kb = chars / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  return '${(kb / 1024).toStringAsFixed(1)} MB';
}

/// 添加失败的提示文案。
String describeKnowledgeFailure(
  AppLocalizations l10n,
  ChatSkillAddFailure failure,
) => switch (failure) {
  ChatSkillAddFailure.emptyContent => l10n.chatSkillsEmptyContent,
  ChatSkillAddFailure.tooLarge => l10n.chatSkillsTooLarge(
    maxChatSkillChars ~/ 1024,
  ),
  ChatSkillAddFailure.tooMany => l10n.chatSkillsTooMany(maxChatSkillCount),
};
