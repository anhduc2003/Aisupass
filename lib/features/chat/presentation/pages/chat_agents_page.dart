import 'package:Aisupass/common/widgets/loading.dart';
import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/routes/app_route.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:Aisupass/features/chat/presentation/widgets/chat_knowledge_import.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Agent 页：一次只选一个工作协议，选中即注入每一轮对话。
///
/// 与技能页的分工：技能是常驻的做法与资料，Agent 是「谁在回答、按什么流程
/// 推进」，因此这里用单选而不是开关。
class ChatAgentsPage extends ConsumerWidget {
  const ChatAgentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final bool isDesktop = isDesktopPlatform;
    final AsyncValue<ChatSkillsState> async = ref.watch(chatSkillsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.chatAgentsTitle),
        actions: <Widget>[
          IconButton(
            onPressed: () =>
                openKnowledgeAddSheet(context, ref, kind: ChatSkillKind.agent),
            icon: Icon(Icons.add_rounded, size: 22.sp),
            tooltip: l10n.chatAgentsAdd,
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
          final List<ChatSkill> agents = state.agents;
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
                  _CurrentAgentCard(agent: state.activeAgent),
                  SizedBox(height: 18.h),
                  _SectionLabel(
                    label: l10n.chatAgentsSection,
                    count: agents.length,
                  ),
                  SizedBox(height: 10.h),
                  _AgentOptionCard(
                    title: l10n.chatAgentsNone,
                    subtitle: l10n.chatAgentsNoneHint,
                    icon: Icons.person_outline_rounded,
                    selected: state.activeAgent == null,
                    onTap: () => ref
                        .read(chatSkillsProvider.notifier)
                        .setActiveAgent(''),
                  ),
                  for (final ChatSkill agent in agents) ...<Widget>[
                    SizedBox(height: 10.h),
                    _AgentOptionCard(
                      title: agent.name,
                      subtitle: formatKnowledgeSize(
                        agent.content.trim().length,
                      ),
                      icon: Icons.smart_toy_outlined,
                      selected: state.activeAgentId == agent.id,
                      onTap: () => ref
                          .read(chatSkillsProvider.notifier)
                          .setActiveAgent(agent.id),
                      onInfo: () => _openAgentSheet(context, ref, agent),
                    ),
                  ],
                  if (agents.isEmpty) ...<Widget>[
                    SizedBox(height: 14.h),
                    Text(
                      l10n.chatAgentsEmpty,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        height: 1.5,
                        color: context.colorScheme.onSurfaceVariant,
                      ),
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

/// 顶部当前选择：一句话说明这段对话现在按谁的流程走。
class _CurrentAgentCard extends StatelessWidget {
  const _CurrentAgentCard({required this.agent});

  final ChatSkill? agent;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;
    final ChatSkill? current = agent;

    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: isDark ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.20)),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.smart_toy_outlined, size: 22.sp, color: scheme.primary),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  current == null
                      ? l10n.chatAgentsNone
                      : l10n.chatAgentsActive(current.name),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  l10n.chatAgentsHint,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    height: 1.4,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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

/// 单条可选 Agent；右侧信息按钮查看全文。
class _AgentOptionCard extends StatelessWidget {
  const _AgentOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.onInfo,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;

    return Container(
      padding: const EdgeInsets.all(1.2),
      decoration: BoxDecoration(
        color: selected
            ? scheme.primary.withValues(alpha: isDark ? 0.85 : 0.75)
            : scheme.outline.withValues(alpha: isDark ? 0.30 : 0.14),
        borderRadius: BorderRadius.circular(17.r),
      ),
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 11.h, 6.w, 11.h),
            child: Row(
              children: <Widget>[
                Icon(
                  icon,
                  size: 20.sp,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w600,
                          color: scheme.onSurface,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        subtitle,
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
                if (selected)
                  Icon(
                    Icons.check_circle_rounded,
                    size: 20.sp,
                    color: scheme.primary,
                  ),
                if (onInfo != null)
                  IconButton(
                    onPressed: onInfo,
                    tooltip: context.l10n.chatAgentsView,
                    icon: Icon(
                      Icons.info_outline_rounded,
                      size: 19.sp,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Agent 详情：看全文，导入的 Agent 可以直接删除。
Future<void> _openAgentSheet(
  BuildContext context,
  WidgetRef ref,
  ChatSkill agent,
) {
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
                          child: Text(
                            agent.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (agent.source != 'builtin')
                          IconButton(
                            tooltip: l10n.chatAgentsDelete,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 20.sp,
                              color: scheme.error,
                            ),
                            onPressed: () async {
                              await ref
                                  .read(chatSkillsProvider.notifier)
                                  .remove(agent.id);
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                              ToastMessage.success(l10n.chatAgentsDeleted);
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
                        agent.content.trim(),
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

/// 对话输入栏用的 Agent 选择弹层：单选，末行为管理入口。
Future<void> showChatAgentSheet(BuildContext context, WidgetRef ref) {
  final AppLocalizations l10n = context.l10n;
  // 弹层自己会被 pop 掉，跳转到管理页要用外面这一层的 context。
  final BuildContext pageContext = context;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext sheetContext) {
      final ColorScheme scheme = sheetContext.colorScheme;
      return Consumer(
        builder: (BuildContext context, WidgetRef ref, Widget? child) {
          final ChatSkillsState state =
              ref.watch(chatSkillsProvider).value ?? const ChatSkillsState();
          final List<ChatSkill> agents = state.agents;

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
              border: Border.all(color: scheme.outline.withValues(alpha: 0.18)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 4.h),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          l10n.chatAgentsTitle,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          pageContext.push(AppRoute.chatAgents);
                        },
                        child: Text(l10n.chatAgentsManage),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.fromLTRB(10.w, 0, 10.w, 20.h),
                    children: <Widget>[
                      ListTile(
                        leading: Icon(
                          Icons.person_outline_rounded,
                          size: 20.sp,
                          color: scheme.onSurfaceVariant,
                        ),
                        title: Text(
                          l10n.chatAgentsNone,
                          style: TextStyle(fontSize: 13.5.sp),
                        ),
                        trailing: state.activeAgent == null
                            ? Icon(
                                Icons.check_rounded,
                                size: 18.sp,
                                color: scheme.primary,
                              )
                            : null,
                        onTap: () {
                          ref
                              .read(chatSkillsProvider.notifier)
                              .setActiveAgent('');
                          Navigator.of(context).pop();
                        },
                      ),
                      for (final ChatSkill agent in agents)
                        ListTile(
                          leading: Icon(
                            Icons.smart_toy_outlined,
                            size: 20.sp,
                            color: state.activeAgentId == agent.id
                                ? scheme.primary
                                : scheme.onSurfaceVariant,
                          ),
                          title: Text(
                            agent.name,
                            style: TextStyle(fontSize: 13.5.sp),
                          ),
                          subtitle: Text(
                            formatKnowledgeSize(agent.content.trim().length),
                            style: TextStyle(fontSize: 11.sp),
                          ),
                          trailing: state.activeAgentId == agent.id
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 18.sp,
                                  color: scheme.primary,
                                )
                              : null,
                          onTap: () {
                            ref
                                .read(chatSkillsProvider.notifier)
                                .setActiveAgent(agent.id);
                            Navigator.of(context).pop();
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
