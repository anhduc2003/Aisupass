import 'package:Aisupass/common/widgets/app_channel_not_ready_hint.dart';
import 'package:Aisupass/common/widgets/loading.dart';
import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/features/susfs/domain/models/susfs_status.dart';
import 'package:Aisupass/features/susfs/presentation/providers/susfs_provider.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// SusFS 控制页。
///
/// 读的是设备上的真实状态：`ksu_susfs` 路径、内核版本、`show` 原文，以及这份
/// 工具自己声明支持的命令。改动类操作只在帮助里出现过对应命令时才出现，
/// 每次执行前二次确认，执行后立刻重新探测。
class SusfsPage extends HookConsumerWidget {
  const SusfsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final bool isDesktop = isDesktopPlatform;
    final AsyncValue<SusfsStatus> async = ref.watch(susfsProbeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.susfsTitle),
        actions: <Widget>[
          IconButton(
            onPressed: () => ref.read(susfsProbeProvider.notifier).refresh(),
            icon: Icon(Icons.refresh_rounded, size: 22.sp),
            tooltip: l10n.susfsRefresh,
          ),
          SizedBox(width: 6.w),
        ],
      ),
      body: async.when(
        loading: () => const Loading(),
        error: (Object error, StackTrace stackTrace) => Center(
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Text(
              l10n.susfsProbeFailed('$error'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5.sp, height: 1.5),
            ),
          ),
        ),
        data: (SusfsStatus status) => Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 760 : double.infinity,
            ),
            child: ListView(
              padding: isDesktop
                  ? const EdgeInsets.fromLTRB(28, 16, 28, 28)
                  : EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 96.h),
              children: <Widget>[
                _StatusCard(status: status),
                SizedBox(height: 16.h),
                if (!status.available) _UnavailableCard(status: status),
                if (status.available) ...<Widget>[
                  if (_hasToggles(status)) _ToggleCard(status: status),
                  if (status.supports('set_uname')) ...<Widget>[
                    SizedBox(height: 16.h),
                    _UnameCard(status: status),
                  ],
                  if (status.supports('add_sus_path')) ...<Widget>[
                    SizedBox(height: 16.h),
                    _SusPathCard(status: status),
                  ],
                ],
                SizedBox(height: 16.h),
                _RawCard(
                  title: l10n.susfsRawShow,
                  body: status.rawShow.isEmpty ? '—' : status.rawShow,
                ),
                if (status.rawUsage.isNotEmpty) ...<Widget>[
                  SizedBox(height: 16.h),
                  _RawCard(title: l10n.susfsRawUsage, body: status.rawUsage),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _hasToggles(SusfsStatus status) =>
      status.supports('enable_log') ||
      status.supportsAny(_hideMountsCommands) ||
      status.supportsAny(_avcSpoofCommands);
}

/// 同一开关在 susfs 2.4 前后改过名字，两个都认。
const List<String> _hideMountsCommands = <String>[
  'hide_sus_mnts_for_all_procs',
  'hide_sus_mnts_for_non_su_procs',
];

const List<String> _avcSpoofCommands = <String>[
  'avc_log_spoofing',
  'enable_avc_log_spoofing',
];

/// 顶部状态卡：能不能用、版本、二进制路径。
class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.status});

  final SusfsStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;
    final bool ok = status.available;

    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
      decoration: BoxDecoration(
        color: (ok ? scheme.primary : scheme.error).withValues(
          alpha: isDark ? 0.12 : 0.06,
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: (ok ? scheme.primary : scheme.error).withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                ok ? Icons.verified_user_outlined : Icons.report_gmailerrorred,
                size: 22.sp,
                color: ok ? scheme.primary : scheme.error,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  status.failed
                      ? l10n.susfsProbeError
                      : ok
                      ? l10n.susfsAvailable
                      : l10n.susfsUnavailable,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              if (status.enabled != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: (status.enabled! ? scheme.primary : scheme.error)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    status.enabled! ? l10n.susfsEnabled : l10n.susfsDisabled,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w700,
                      color: status.enabled! ? scheme.primary : scheme.error,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 10.h),
          _KeyValue(
            label: l10n.susfsBinary,
            value: status.binaryPath.isEmpty ? '—' : status.binaryPath,
          ),
          _KeyValue(
            label: l10n.susfsKernelVersion,
            value: status.kernelVersion.isEmpty ? '—' : status.kernelVersion,
          ),
          _KeyValue(
            label: l10n.susfsToolVersion,
            value: status.moduleVersion.isEmpty ? '—' : status.moduleVersion,
          ),
          _KeyValue(
            label: l10n.susfsCommands,
            value: status.commands.isEmpty
                ? '—'
                : status.commands.toList(growable: false).join(', '),
          ),
        ],
      ),
    );
  }
}

/// 不可用时的说明：分清「通道没连上」与「内核没有 susfs」。
class _UnavailableCard extends StatelessWidget {
  const _UnavailableCard({required this.status});

  final SusfsStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    if (status.failed) {
      return AppChannelNotReadyHint(
        message: l10n.susfsProbeFailed(
          status.probeError.isEmpty ? '—' : status.probeError,
        ),
      );
    }
    return Text(
      l10n.susfsMissingHint,
      style: TextStyle(
        fontSize: 12.5.sp,
        height: 1.55,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}

/// 开关类命令：只有 help 里出现过的才显示。
class _ToggleCard extends HookConsumerWidget {
  const _ToggleCard({required this.status});

  final SusfsStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;

    Future<void> apply(String command, bool enable) async {
      final bool? confirmed = await _confirm(
        context,
        title: l10n.susfsConfirmTitle,
        body: l10n.susfsConfirmBody('$command ${enable ? 1 : 0}'),
      );
      if (confirmed != true || !context.mounted) return;
      try {
        final String output = await ref
            .read(susfsProbeProvider.notifier)
            .run('$command ${enable ? 1 : 0}');
        if (!context.mounted) return;
        ToastMessage.success(output.isEmpty ? l10n.susfsApplied : output);
      } catch (error) {
        if (context.mounted) ToastMessage.error('$error');
      }
    }

    return _SectionCard(
      title: l10n.susfsToggles,
      children: <Widget>[
        if (status.supports('enable_log'))
          _ToggleRow(
            label: l10n.susfsEnableLog,
            onEnable: () => apply('enable_log', true),
            onDisable: () => apply('enable_log', false),
          ),
        for (final String command in _hideMountsCommands)
          if (status.supports(command))
            _ToggleRow(
              label: l10n.susfsHideMounts,
              onEnable: () => apply(command, true),
              onDisable: () => apply(command, false),
            ),
        for (final String command in _avcSpoofCommands)
          if (status.supports(command))
            _ToggleRow(
              label: l10n.susfsAvcSpoof,
              onEnable: () => apply(command, true),
              onDisable: () => apply(command, false),
            ),
      ],
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.onEnable,
    required this.onDisable,
  });

  final String label;
  final VoidCallback onEnable;
  final VoidCallback onDisable;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(label, style: TextStyle(fontSize: 13.sp)),
          ),
          TextButton(
            onPressed: onEnable,
            child: Text(l10n.susfsOn, style: TextStyle(fontSize: 12.sp)),
          ),
          SizedBox(width: 4.w),
          TextButton(
            onPressed: onDisable,
            child: Text(l10n.susfsOff, style: TextStyle(fontSize: 12.sp)),
          ),
        ],
      ),
    );
  }
}

/// 内核版本串伪装（`set_uname <release> <version>`）。
class _UnameCard extends HookConsumerWidget {
  const _UnameCard({required this.status});

  final SusfsStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final TextEditingController release = useTextEditingController();
    final TextEditingController version = useTextEditingController();

    Future<void> apply() async {
      final String r = release.text.trim();
      final String v = version.text.trim();
      if (r.isEmpty || v.isEmpty) {
        ToastMessage.show(l10n.susfsUnameHint);
        return;
      }
      final bool? confirmed = await _confirm(
        context,
        title: l10n.susfsConfirmTitle,
        body: l10n.susfsConfirmBody('set_uname $r $v'),
      );
      if (confirmed != true || !context.mounted) return;
      try {
        final String output = await ref
            .read(susfsProbeProvider.notifier)
            .run('set_uname $r $v');
        if (!context.mounted) return;
        ToastMessage.success(output.isEmpty ? l10n.susfsApplied : output);
      } catch (error) {
        if (context.mounted) ToastMessage.error('$error');
      }
    }

    return _SectionCard(
      title: l10n.susfsUnameSpoof,
      children: <Widget>[
        Text(
          l10n.susfsUnameHint,
          style: TextStyle(
            fontSize: 11.5.sp,
            height: 1.45,
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: release,
          decoration: InputDecoration(
            labelText: l10n.susfsUnameRelease,
            isDense: true,
          ),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: version,
          decoration: InputDecoration(
            labelText: l10n.susfsUnameVersion,
            isDense: true,
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(onPressed: apply, child: Text(l10n.susfsApply)),
        ),
      ],
    );
  }
}

/// 隐藏一条路径（`add_sus_path <path>`）。
class _SusPathCard extends HookConsumerWidget {
  const _SusPathCard({required this.status});

  final SusfsStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final TextEditingController path = useTextEditingController();

    Future<void> apply() async {
      final String value = path.text.trim();
      if (!value.startsWith('/')) {
        ToastMessage.show(l10n.susfsPathHint);
        return;
      }
      final bool? confirmed = await _confirm(
        context,
        title: l10n.susfsConfirmTitle,
        body: l10n.susfsConfirmBody('add_sus_path $value'),
      );
      if (confirmed != true || !context.mounted) return;
      try {
        final String output = await ref
            .read(susfsProbeProvider.notifier)
            .run('add_sus_path $value');
        if (!context.mounted) return;
        ToastMessage.success(output.isEmpty ? l10n.susfsApplied : output);
      } catch (error) {
        if (context.mounted) ToastMessage.error('$error');
      }
    }

    return _SectionCard(
      title: l10n.susfsSusPath,
      children: <Widget>[
        Text(
          l10n.susfsPathHint,
          style: TextStyle(
            fontSize: 11.5.sp,
            height: 1.45,
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 8.h),
        TextField(
          controller: path,
          decoration: InputDecoration(
            labelText: l10n.susfsPathField,
            hintText: '/data/local/tmp/example',
            isDense: true,
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(onPressed: apply, child: Text(l10n.susfsApply)),
        ),
      ],
    );
  }
}

/// 一段可复制的原文输出。
class _RawCard extends StatelessWidget {
  const _RawCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return _SectionCard(
      title: title,
      children: <Widget>[
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: SelectableText(
            body,
            style: TextStyle(
              fontSize: 11.sp,
              height: 1.45,
              fontFamily: 'monospace',
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;
    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
      decoration: BoxDecoration(
        color: scheme.outline.withValues(alpha: isDark ? 0.28 : 0.12),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          SizedBox(height: 6.h),
          ...children,
        ],
      ),
    );
  }
}

class _KeyValue extends StatelessWidget {
  const _KeyValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 110.w,
            child: Text(
              label,
              style: TextStyle(fontSize: 11.sp, color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: TextStyle(fontSize: 11.sp, color: scheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

Future<bool?> _confirm(
  BuildContext context, {
  required String title,
  required String body,
}) {
  final AppLocalizations l10n = context.l10n;
  return showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.aiCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.susfsApply),
        ),
      ],
    ),
  );
}
