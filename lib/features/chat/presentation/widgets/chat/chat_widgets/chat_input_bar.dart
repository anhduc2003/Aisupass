import 'dart:io';

import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/features/chat/data/datasources/chat_attachment_store.dart';
import 'package:Aisupass/features/chat/domain/models/chat_attachment.dart';
import 'package:Aisupass/features/chat/domain/models/chat_prompt.dart';
import 'package:Aisupass/features/chat/domain/models/chat_skill.dart';
import 'package:Aisupass/features/chat/presentation/pages/chat_agents_page.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_action_provider.dart';
import 'package:Aisupass/features/chat/presentation/providers/chat_skill_provider.dart';
import 'package:Aisupass/features/chat/presentation/widgets/chat/chat_widgets/chat_prompt_sheet.dart';
import 'package:Aisupass/features/chat/presentation/widgets/chat/chat_widgets/prompt_expand_sheet.dart';
import 'package:Aisupass/features/github/domain/models/github_chat_repo.dart';
import 'package:Aisupass/features/github/presentation/providers/github_chat_provider.dart';
import 'package:Aisupass/features/github/presentation/widgets/github_chat_repo_sheet.dart';
import 'package:Aisupass/features/il2cpp/presentation/providers/il2cpp_provider.dart';
import 'package:Aisupass/features/il2cpp/presentation/widgets/il2cpp_app_sheet.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 对话输入栏：多行输入 + 提示词库 + 附件 + 发送/停止。
///
/// 桌面端支持 Enter 发送、Shift + Enter 换行。
class ChatInputBar extends HookConsumerWidget {
  const ChatInputBar({
    super.key,
    required this.streaming,
    required this.onSend,
    required this.onStop,
  });

  final bool streaming;
  final void Function(String text, List<ChatAttachment> attachments) onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme colors = context.colorScheme;
    final bool isDark = context.isDark;
    final bool isDesktop = isDesktopPlatform;
    final TextEditingController controller = useTextEditingController();
    final TextEditingValue value = useValueListenable(controller);
    final ValueNotifier<List<ChatAttachment>> attachments =
        useState<List<ChatAttachment>>(const <ChatAttachment>[]);
    final ValueNotifier<bool> picking = useState<bool>(false);
    final bool canSend =
        value.text.trim().isNotEmpty || attachments.value.isNotEmpty;
    // 当前 Agent：按钮高亮并显示名字，让用户随时知道这段话按什么流程答。
    final ChatSkill? activeAgent = ref
        .watch(chatSkillsProvider)
        .value
        ?.activeAgent;
    // 选中的 GitHub 仓库：chip 常驻输入栏，AI 工具默认读写它。
    final GithubChatRepo? chatRepo = ref
        .watch(githubChatRepoSelectionProvider)
        .value;
    // IL2CPP 目标应用：选好后 chip 显示图标与名称，AI 工具直接用这个包。
    final String il2cppTarget = ref.watch(il2CppTargetProvider).value ?? '';
    final List<Il2CppAppChoice> il2cppChoices =
        ref.watch(il2CppAppChoicesProvider).value ??
        const <Il2CppAppChoice>[];
    String il2cppLabel = il2cppTarget;
    for (final Il2CppAppChoice app in il2cppChoices) {
      if (app.package == il2cppTarget) {
        il2cppLabel = app.label;
        break;
      }
    }

    void submit() {
      if (streaming || !canSend) return;
      final String text = controller.text.trim();
      final List<ChatAttachment> files = List<ChatAttachment>.unmodifiable(
        attachments.value,
      );
      controller.clear();
      attachments.value = const <ChatAttachment>[];
      onSend(text, files);
    }

    /// 把提示词插入到光标位置，保留已输入的内容。
    void insertPrompt(ChatPrompt prompt) {
      final String current = controller.text;
      final String next = current.trim().isEmpty
          ? prompt.content
          : '${current.trimRight()}\n${prompt.content}';
      controller.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
    }

    /// 扩展当前输入：结果放到面板里让用户过目，确认后才替换输入框。
    ///
    /// 不在点击时直接改输入框：改写可能加进用户并不需要的一句话，先摆出来更稳妥。
    Future<void> handleExpand() async {
      final String current = controller.text.trim();
      if (current.isEmpty || streaming) return;
      final String? expanded = await showPromptExpandSheet(
        context,
        input: current,
      );
      if (expanded == null || expanded.isEmpty || !context.mounted) return;
      controller.value = TextEditingValue(
        text: expanded,
        selection: TextSelection.collapsed(offset: expanded.length),
      );
    }

    /// 选文件：不再按扩展名限制，也不按类型分三档。
    ///
    /// 类型由 [ChatAttachmentStore] 按内容嗅探决定；体积只影响发送方式
    /// （内联 / 截断 + 分页 / 只给路径），不再直接拒收。
    Future<void> handleAttach() async {
      if (streaming || picking.value) return;
      picking.value = true;
      try {
        final FilePickerResult? picked = await FilePicker.pickFiles(
          allowMultiple: true,
        );
        if (picked == null || picked.files.isEmpty || !context.mounted) return;

        final ChatAttachmentStore store = ref.read(chatAttachmentStoreProvider);
        final List<ChatAttachment> added = <ChatAttachment>[];
        for (final PlatformFile file in picked.files) {
          if (!context.mounted) return;
          final ChatAttachment? item = await store.save(file);
          if (item == null) {
            ToastMessage.error(l10n.chatAttachFailed);
            continue;
          }
          added.add(item);
        }
        if (added.isEmpty || !context.mounted) return;

        final int remain = maxChatAttachments - attachments.value.length;
        if (remain <= 0) {
          ToastMessage.show(l10n.chatAttachLimit(maxChatAttachments));
          return;
        }
        if (added.length > remain) {
          ToastMessage.show(l10n.chatAttachLimit(maxChatAttachments));
        }
        attachments.value = <ChatAttachment>[
          ...attachments.value,
          ...added.take(remain),
        ];
      } catch (_) {
        if (context.mounted) ToastMessage.error(l10n.chatAttachFailed);
      } finally {
        if (context.mounted) picking.value = false;
      }
    }

    final double radius = isDesktop ? 22 : 22.r;

    Widget field = TextField(
      controller: controller,
      minLines: 1,
      maxLines: 5,
      keyboardType: TextInputType.multiline,
      textInputAction: TextInputAction.newline,
      style: TextStyle(
        fontSize: isDesktop ? 14 : 14.sp,
        height: 1.45,
        color: colors.onSurface,
      ),
      decoration: InputDecoration(
        hintText: l10n.chatInputHint,
        hintStyle: TextStyle(
          fontSize: isDesktop ? 13.5 : 13.5.sp,
          color: colors.onSurfaceVariant.withValues(alpha: 0.8),
        ),
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.fromLTRB(
          isDesktop ? 14 : 14.w,
          isDesktop ? 12 : 12.h,
          isDesktop ? 14 : 14.w,
          0,
        ),
      ),
    );

    if (isDesktop) {
      field = Shortcuts(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): _SendIntent(),
          SingleActivator(LogicalKeyboardKey.numpadEnter): _SendIntent(),
        },
        child: Actions(
          actions: <Type, Action<Intent>>{
            _SendIntent: CallbackAction<_SendIntent>(
              onInvoke: (_) {
                submit();
                return null;
              },
            ),
          },
          child: field,
        ),
      );
    }

    /// 输入框与右下角的按钮同处一个圆角容器，视觉上是一整块输入区。
    final Widget composer = Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(
          alpha: isDark ? 0.35 : 0.5,
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: colors.outline.withValues(alpha: isDark ? 0.26 : 0.14),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          field,
          Padding(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? 6 : 6.w,
              0,
              isDesktop ? 6 : 6.w,
              isDesktop ? 6 : 6.h,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: _RepoChip(repo: chatRepo, isDesktop: isDesktop),
                        ),
                        SizedBox(width: isDesktop ? 4 : 4.w),
                        Flexible(
                          child: _Il2CppChip(
                            package: il2cppTarget,
                            label: il2cppLabel,
                            isDesktop: isDesktop,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _BarIconButton(
                  icon: Icons.smart_toy_outlined,
                  highlight: activeAgent != null,
                  tooltip: activeAgent == null
                      ? l10n.chatAgentsComposerTooltip
                      : l10n.chatAgentsActive(activeAgent.name),
                  onTap: () => showChatAgentSheet(context, ref),
                ),
                SizedBox(width: isDesktop ? 2 : 2.w),
                _BarIconButton(
                  icon: Icons.tips_and_updates_outlined,
                  tooltip: l10n.chatPromptTitle,
                  onTap: streaming
                      ? null
                      : () =>
                            showChatPromptSheet(context, onPick: insertPrompt),
                ),
                SizedBox(width: isDesktop ? 2 : 2.w),
                SizedBox(width: isDesktop ? 2 : 2.w),
                _BarIconButton(
                  icon: Icons.auto_awesome_outlined,
                  tooltip: l10n.chatPromptExpandTooltip,
                  onTap: streaming || value.text.trim().isEmpty
                      ? null
                      : handleExpand,
                ),
                SizedBox(width: isDesktop ? 2 : 2.w),
                _BarIconButton(
                  icon: Icons.attach_file_rounded,
                  tooltip: l10n.chatAttachTitle,
                  loading: picking.value,
                  onTap: streaming ? null : handleAttach,
                ),
                SizedBox(width: isDesktop ? 6 : 6.w),
                _SendButton(
                  streaming: streaming,
                  enabled: canSend,
                  onSend: submit,
                  onStop: onStop,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (attachments.value.isNotEmpty) ...<Widget>[
          SizedBox(
            height: isDesktop ? 68 : 64.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 4 : 4.w),
              itemCount: attachments.value.length,
              separatorBuilder: (BuildContext _, int _) =>
                  SizedBox(width: isDesktop ? 8 : 8.w),
              itemBuilder: (BuildContext context, int index) {
                final ChatAttachment attachment = attachments.value[index];
                return _AttachmentPreview(
                  attachment: attachment,
                  onRemove: () => attachments.value = <ChatAttachment>[
                    for (final ChatAttachment item in attachments.value)
                      if (item.id != attachment.id) item,
                  ],
                );
              },
            ),
          ),
          SizedBox(height: isDesktop ? 8 : 8.h),
        ],
        composer,
      ],
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 24 : 12.w,
        isDesktop ? 10 : 10.h,
        isDesktop ? 24 : 12.w,
        isDesktop ? 14 : 10.h,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.outline.withValues(alpha: isDark ? 0.22 : 0.12),
          ),
        ),
      ),
      child: isDesktop
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: content,
              ),
            )
          : content,
    );
  }
}

class _SendIntent extends Intent {
  const _SendIntent();
}

/// 输入框右下角的图标按钮。
class _BarIconButton extends HookWidget {
  const _BarIconButton({
    required this.icon,
    required this.tooltip,
    this.onTap,
    this.loading = false,
    this.highlight = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;
  final bool loading;

  /// 处于激活状态时用主题色描出，与普通工具按钮区分。
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colorScheme;
    final bool isDesktop = isDesktopPlatform;
    final bool disabled = onTap == null;

    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: isDesktop ? 32 : 32.w,
        height: isDesktop ? 32 : 32.h,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(isDesktop ? 10 : 10.r),
          child: Center(
            child: loading
                ? SizedBox(
                    width: 14.w,
                    height: 14.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: colors.primary,
                    ),
                  )
                : Icon(
                    icon,
                    size: isDesktop ? 18 : 18.sp,
                    color: disabled
                        ? colors.onSurfaceVariant.withValues(alpha: 0.45)
                        : highlight
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
          ),
        ),
      ),
    );
  }
}

/// 输入框上方的附件预览，右上角带移除按钮。
class _AttachmentPreview extends HookWidget {
  const _AttachmentPreview({required this.attachment, required this.onRemove});

  final ChatAttachment attachment;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colorScheme;
    final bool isDesktop = isDesktopPlatform;
    final double height = isDesktop ? 56 : 52.h;

    final Widget body = attachment.isImage
        ? Image.file(
            File(attachment.path),
            width: height,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (BuildContext context, Object error, StackTrace? _) =>
                Container(
                  width: height,
                  height: height,
                  alignment: Alignment.center,
                  color: colors.surfaceContainerHighest,
                  child: Icon(
                    Icons.broken_image_outlined,
                    size: 18.sp,
                    color: colors.onSurfaceVariant,
                  ),
                ),
          )
        : Container(
            width: isDesktop ? 150 : 130.w,
            height: height,
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            alignment: Alignment.centerLeft,
            color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.description_outlined,
                  size: 15.sp,
                  color: colors.onSurfaceVariant,
                ),
                SizedBox(width: 5.w),
                Expanded(
                  child: Text(
                    attachment.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      height: 1.3,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          );

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(isDesktop ? 10 : 10.r),
          child: body,
        ),
        Positioned(
          top: 3,
          right: 3,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.outline.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                Icons.close_rounded,
                size: 12,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.streaming,
    required this.enabled,
    required this.onSend,
    required this.onStop,
  });

  final bool streaming;
  final bool enabled;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colorScheme;
    final bool isDesktop = isDesktopPlatform;
    final bool active = streaming || enabled;

    return Tooltip(
      message: streaming ? context.l10n.chatStop : context.l10n.chatSend,
      child: SizedBox(
        width: isDesktop ? 34 : 34.w,
        height: isDesktop ? 34 : 34.h,
        child: Material(
          color: active
              ? colors.primary
              : colors.onSurface.withValues(alpha: 0.08),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: streaming ? onStop : (enabled ? onSend : null),
            child: Icon(
              streaming ? Icons.stop_rounded : Icons.arrow_upward_rounded,
              size: isDesktop ? 18 : 18.sp,
              color: active
                  ? colors.onPrimary
                  : colors.onSurfaceVariant.withValues(alpha: 0.55),
            ),
          ),
        ),
      ),
    );
  }
}

/// 输入栏左侧的仓库 chip：没选时提示「选 repo」，选中后显示 owner/name。
class _RepoChip extends StatelessWidget {
  const _RepoChip({required this.repo, required this.isDesktop});

  final GithubChatRepo? repo;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colorScheme;
    final bool active = repo != null;
    return Padding(
      padding: EdgeInsets.only(left: isDesktop ? 2 : 2.w),
      child: Tooltip(
        message: active
            ? context.l10n.githubChatChipTooltip
            : context.l10n.githubChatPickRepo,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => showGithubChatRepoSheet(context),
          child: Container(
            height: isDesktop ? 26 : 26.h,
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 8 : 8.w),
            constraints: BoxConstraints(maxWidth: isDesktop ? 190 : 150.w),
            decoration: BoxDecoration(
              color: active
                  ? colors.primary.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active
                    ? colors.primary.withValues(alpha: 0.35)
                    : colors.outline.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  active ? Icons.code_rounded : Icons.add_link_rounded,
                  size: isDesktop ? 14 : 14.sp,
                  color: active ? colors.primary : colors.onSurfaceVariant,
                ),
                SizedBox(width: isDesktop ? 4 : 4.w),
                Flexible(
                  child: Text(
                    active ? repo!.fullName : context.l10n.githubChatPickRepo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: isDesktop ? 11 : 11.sp,
                      fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                      color: active ? colors.primary : colors.onSurfaceVariant,
                    ),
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

/// 输入栏的 IL2CPP 目标应用 chip：显示应用图标与名称。
class _Il2CppChip extends ConsumerWidget {
  const _Il2CppChip({
    required this.package,
    required this.label,
    required this.isDesktop,
  });

  final String package;
  final String label;
  final bool isDesktop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme colors = context.colorScheme;
    final bool active = package.isNotEmpty;
    return Tooltip(
      message: active
          ? context.l10n.il2cppChipTooltip
          : context.l10n.il2cppPickAppChip,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          final String? picked = await showIl2CppAppSheet(context);
          if (picked == null) return;
          await ref.read(il2CppTargetProvider.notifier).select(picked);
        },
        child: Container(
          height: isDesktop ? 26 : 26.h,
          padding: EdgeInsets.symmetric(horizontal: isDesktop ? 8 : 8.w),
          constraints: BoxConstraints(maxWidth: isDesktop ? 190 : 150.w),
          decoration: BoxDecoration(
            color: active
                ? colors.tertiary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? colors.tertiary.withValues(alpha: 0.35)
                  : colors.outline.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (active)
                Il2CppAppIcon(package: package, size: isDesktop ? 15 : 15.sp)
              else
                Icon(
                  Icons.widgets_outlined,
                  size: isDesktop ? 14 : 14.sp,
                  color: colors.onSurfaceVariant,
                ),
              SizedBox(width: isDesktop ? 4 : 4.w),
              Flexible(
                child: Text(
                  active ? label : context.l10n.il2cppPickAppChip,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isDesktop ? 11 : 11.sp,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                    color: active ? colors.tertiary : colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (active) ...<Widget>[
                SizedBox(width: isDesktop ? 4 : 4.w),
                // 一键取消目标应用：不必再打开选择器才能不选。
                Semantics(
                  button: true,
                  label: context.l10n.il2cppClear,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () =>
                        ref.read(il2CppTargetProvider.notifier).select(''),
                    child: SizedBox(
                      width: isDesktop ? 18 : 18.w,
                      height: isDesktop ? 20 : 20.h,
                      child: Icon(
                        Icons.close_rounded,
                        size: isDesktop ? 13 : 13.sp,
                        color: colors.tertiary.withValues(alpha: 0.75),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
