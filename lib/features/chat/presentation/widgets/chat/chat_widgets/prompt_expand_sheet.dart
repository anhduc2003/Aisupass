import 'dart:async';

import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/features/chat/domain/prompt_expand.dart';
import 'package:Aisupass/features/chat/presentation/providers/prompt_expand_provider.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 打开「扩展提示词」面板，返回用户确认后的提示词；取消返回 null。
Future<String?> showPromptExpandSheet(
  BuildContext context, {
  required String input,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
    ),
    builder: (BuildContext sheetContext) => _PromptExpandSheet(input: input),
  );
}

/// 就当前输入请求一次扩展，结果先给用户看，确认后才写回输入框。
///
/// 这里刻意让结果可编辑：模型改写有时候会加一句用户不需要的话，直接替换输入框
/// 等于替用户做决定，先摆出来让他改更稳妥。
class _PromptExpandSheet extends HookConsumerWidget {
  const _PromptExpandSheet({required this.input});

  final String input;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme colors = context.colorScheme;
    final bool isDesktop = isDesktopPlatform;
    final TextEditingController controller = useTextEditingController();
    final ValueNotifier<bool> working = useState<bool>(true);
    final ValueNotifier<String> note = useState<String>('');

    // 当前界面语言下，模型应该用哪种语言输出。
    // 在 build 里算好再交给异步流程：Localizations 只能在这个上下文里读。
    final String languageName = switch (Localizations.localeOf(
      context,
    ).languageCode) {
      'zh' => 'Chinese',
      'en' => 'English',
      _ => 'tiếng Việt',
    };

    Future<void> run() async {
      working.value = true;
      note.value = '';
      final PromptExpandResult result = await ref
          .read(promptExpanderProvider)
          .expand(
            input: input,
            labels: _labels(l10n),
            languageName: languageName,
          );
      if (!context.mounted) return;
      controller.text = result.text;
      note.value = result.usedModel ? '' : result.note;
      working.value = false;
    }

    useEffect(() {
      unawaited(run());
      return null;
    }, const <Object?>[]);

    final double maxHeight = MediaQuery.sizeOf(context).height * 0.78;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Header(
                title: l10n.chatPromptExpandTitle,
                subtitle: l10n.chatPromptExpandSubtitle,
                onClose: () => Navigator.of(context).pop(),
              ),
              Flexible(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isDesktop ? 20 : 16.w,
                    0,
                    isDesktop ? 20 : 16.w,
                    isDesktop ? 12 : 12.h,
                  ),
                  child: working.value
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: colors.primary,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Text(
                                l10n.chatPromptExpandWorking,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        )
                      : TextField(
                          controller: controller,
                          maxLines: null,
                          expands: true,
                          textAlignVertical: TextAlignVertical.top,

                          style: TextStyle(
                            fontSize: isDesktop ? 13.5 : 13.sp,
                            height: 1.5,
                            color: colors.onSurface,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: colors.surfaceContainerHighest
                                .withValues(alpha: context.isDark ? 0.35 : 0.5),
                            contentPadding: EdgeInsets.all(
                              isDesktop ? 12 : 12.r,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12.r),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                ),
              ),
              if (note.value.isNotEmpty)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    isDesktop ? 20 : 16.w,
                    0,
                    isDesktop ? 20 : 16.w,
                    isDesktop ? 8 : 8.h,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.info_outline_rounded,
                        size: 14.sp,
                        color: colors.onSurfaceVariant,
                      ),
                      SizedBox(width: 6.w),
                      Expanded(
                        child: Text(
                          note.value == PromptExpandNotes.aiUnavailable
                              ? l10n.chatPromptExpandLocalNote
                              : l10n.chatPromptExpandFailedNote,
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 20 : 16.w,
                  0,
                  isDesktop ? 20 : 16.w,
                  isDesktop ? 16 : 14.h,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    TextButton.icon(
                      onPressed: working.value ? null : () => unawaited(run()),
                      icon: Icon(Icons.refresh_rounded, size: 16.sp),
                      label: Text(l10n.chatPromptExpandRetry),
                    ),
                    SizedBox(width: 8.w),
                    FilledButton(
                      onPressed: working.value
                          ? null
                          : () => Navigator.of(
                              context,
                            ).pop(controller.text.trim()),
                      child: Text(l10n.chatPromptExpandApply),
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

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.onClose,
  });

  final String title;
  final String subtitle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = context.colorScheme;
    final bool isDesktop = isDesktopPlatform;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 20 : 16.w,
        isDesktop ? 16 : 14.h,
        isDesktop ? 8 : 6.w,
        isDesktop ? 8 : 8.h,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontSize: isDesktop ? 15 : 15.sp,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                SizedBox(height: 3.h),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: isDesktop ? 12 : 11.5.sp,
                    height: 1.4,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: Icon(Icons.close_rounded, size: 18.sp),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          ),
        ],
      ),
    );
  }
}

/// 把本地化文案装进模板需要的形状。
PromptExpandLabels _labels(AppLocalizations l10n) => PromptExpandLabels(
  goal: l10n.promptExpandSectionGoal,
  context: l10n.promptExpandSectionContext,
  steps: l10n.promptExpandSectionSteps,
  constraints: l10n.promptExpandSectionConstraints,
  output: l10n.promptExpandSectionOutput,
  contextLines: <String>[
    l10n.promptExpandContextDevice,
    l10n.promptExpandContextChannel,
  ],
  stepLines: <String>[
    l10n.promptExpandStepInspect,
    l10n.promptExpandStepVerify,
    l10n.promptExpandStepAnswer,
  ],
  constraintLines: <String>[
    l10n.promptExpandConstraintTools,
    l10n.promptExpandConstraintNoExternal,
    l10n.promptExpandConstraintBrief,
  ],
  outputLines: <String>[
    l10n.promptExpandOutputConclusion,
    l10n.promptExpandOutputEvidence,
  ],
);
