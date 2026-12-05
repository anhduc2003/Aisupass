import 'package:Aisupass/common/widgets/app_channel_not_ready_hint.dart';
import 'package:Aisupass/common/widgets/loading.dart';
import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/features/frida/domain/models/frida_install.dart';
import 'package:Aisupass/features/frida/domain/models/frida_status.dart';
import 'package:Aisupass/features/frida/domain/models/frida_target.dart';
import 'package:Aisupass/features/frida/presentation/providers/frida_provider.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Frida 管理页：启停 frida-server、写脚本、注入目标、看日志。
///
/// 二进制不随应用分发，也不自动下载：frida-server 必须以 root 运行，来源不明
/// 的二进制等于把 root 交出去。页面只认设备上已经存在的文件，缺了就说明缺什么。
class FridaPage extends HookConsumerWidget {
  const FridaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final bool isDesktop = isDesktopPlatform;
    final AsyncValue<FridaStatus> async = ref.watch(fridaProbeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.fridaTitle),
        actions: <Widget>[
          IconButton(
            onPressed: () => ref.read(fridaProbeProvider.notifier).refresh(),
            icon: Icon(Icons.refresh_rounded, size: 22.sp),
            tooltip: l10n.fridaRefresh,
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
              l10n.fridaProbeFailed('$error'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5.sp, height: 1.5),
            ),
          ),
        ),
        data: (FridaStatus status) => Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isDesktop ? 760 : double.infinity,
            ),
            child: ListView(
              padding: isDesktop
                  ? const EdgeInsets.fromLTRB(28, 16, 28, 28)
                  : EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 96.h),
              children: <Widget>[
                _ServerCard(status: status),
                SizedBox(height: 16.h),
                if (status.failed) ...<Widget>[
                  AppChannelNotReadyHint(message: l10n.susfsProbeError),
                  SizedBox(height: 16.h),
                ],
                if (!status.failed &&
                    (!status.serverAvailable || !status.canInject)) ...<Widget>[
                  if (!status.serverAvailable)
                    _Hint(l10n.fridaMissingHint)
                  else
                    _Hint(l10n.fridaInjectMissing),
                  SizedBox(height: 12.h),
                  const _InstallSection(),
                  SizedBox(height: 16.h),
                ],
                if (status.serverAvailable) ...<Widget>[
                  _RunCard(status: status),
                  SizedBox(height: 16.h),
                  _LogCard(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// frida-server 状态与启停。
class _ServerCard extends HookConsumerWidget {
  const _ServerCard({required this.status});

  final FridaStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;
    final ValueNotifier<bool> busy = useState<bool>(false);

    Future<void> run(
      Future<String> Function() action, {
      bool confirm = false,
    }) async {
      if (busy.value) return;
      if (confirm) {
        final bool? ok = await _confirm(
          context,
          title: l10n.fridaConfirmTitle,
          body: l10n.fridaConfirmBody,
        );
        if (ok != true || !context.mounted) return;
      }
      busy.value = true;
      try {
        final String output = await action();
        if (!context.mounted) return;
        ToastMessage.success(output);
      } catch (error) {
        if (context.mounted) ToastMessage.error('$error');
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: isDark ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                status.serverAvailable
                    ? Icons.bolt_rounded
                    : Icons.report_gmailerrorred,
                size: 22.sp,
                color: status.serverAvailable ? scheme.primary : scheme.error,
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  status.failed
                      ? l10n.susfsProbeError
                      : status.serverAvailable
                      ? l10n.fridaAvailable
                      : l10n.fridaMissing,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (status.serverAvailable)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: (status.running ? scheme.primary : scheme.error)
                        .withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                  child: Text(
                    status.running ? l10n.fridaRunning : l10n.fridaStopped,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight: FontWeight.w700,
                      color: status.running ? scheme.primary : scheme.error,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          _KeyValue(
            label: l10n.fridaServerPath,
            value: status.serverPath.isEmpty ? '—' : status.serverPath,
          ),
          _KeyValue(
            label: l10n.fridaVersion,
            value: status.serverVersion.isEmpty ? '—' : status.serverVersion,
          ),
          _KeyValue(
            label: l10n.fridaPid,
            value: status.pid.isEmpty ? '—' : status.pid,
          ),
          _KeyValue(
            label: l10n.fridaInjectPath,
            value: status.injectPath.isEmpty ? '—' : status.injectPath,
          ),
          if (status.serverAvailable) ...<Widget>[
            SizedBox(height: 8.h),
            Row(
              children: <Widget>[
                FilledButton(
                  onPressed: busy.value || status.running
                      ? null
                      : () => run(
                          () => ref.read(fridaProbeProvider.notifier).start(),
                          confirm: true,
                        ),
                  child: Text(l10n.fridaStart),
                ),
                SizedBox(width: 8.w),
                OutlinedButton(
                  onPressed: busy.value || !status.running
                      ? null
                      : () => run(
                          () => ref.read(fridaProbeProvider.notifier).stop(),
                        ),
                  child: Text(l10n.fridaStop),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 自动安装：缺 frida-server 或 frida-inject 时，从官方 release 拉到设备。
///
/// 下载与解压发生在应用内，装之前在对话框里说明来源和体积；装完立刻重探，
/// 界面上显示的仍是设备上真实的文件，不是「刚才应该装好了」。
class _InstallSection extends HookConsumerWidget {
  const _InstallSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final FridaInstallState install = ref.watch(fridaInstallProvider);

    Future<void> run() async {
      if (install.busy) return;
      final bool? ok = await _confirm(
        context,
        title: l10n.fridaAutoInstallTitle,
        body: l10n.fridaAutoInstallBody,
        confirmLabel: l10n.fridaAutoInstall,
      );
      if (ok != true || !context.mounted) return;
      final FridaInstallResult? result = await ref
          .read(fridaInstallProvider.notifier)
          .install();
      if (!context.mounted) return;
      if (result != null) {
        ToastMessage.success(
          l10n.fridaInstallDone(result.version, result.arch),
        );
      } else {
        final String? error = ref.read(fridaInstallProvider).error;
        if (error != null) {
          ToastMessage.error(_installErrorText(l10n, error));
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (install.busy) ...<Widget>[
          Row(
            children: <Widget>[
              SizedBox(
                width: 14.w,
                height: 14.w,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  _installProgressText(l10n, install.event),
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
            ],
          ),
        ] else
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              onPressed: run,
              icon: Icon(Icons.system_update_alt_rounded, size: 18.sp),
              label: Text(l10n.fridaAutoInstall),
            ),
          ),
        if (!install.busy && install.error != null) ...<Widget>[
          SizedBox(height: 8.h),
          _Hint(_installErrorText(l10n, install.error!)),
        ],
      ],
    );
  }
}

/// 阶段文案集中在这里：数据源只上报阶段与进度，不拼用户可见的句子。
String _installProgressText(AppLocalizations l10n, FridaInstallEvent? event) {
  if (event == null) return l10n.fridaInstallDetect;
  return switch (event.stage) {
    FridaInstallStage.detect => l10n.fridaInstallDetect,
    FridaInstallStage.resolve => l10n.fridaInstallResolve,
    FridaInstallStage.download => l10n.fridaInstallDownloading(
      event.asset,
      event.percent >= 0 ? '${event.percent}%' : '…',
    ),
    FridaInstallStage.decompress => l10n.fridaInstallDecompressing(event.asset),
    FridaInstallStage.push => l10n.fridaInstallPushing(event.asset),
    FridaInstallStage.done => '',
  };
}

/// 错误码 → 文案：错误细节（设备/网络原文）附在后面，不吞掉。
String _installErrorText(AppLocalizations l10n, String error) {
  final int split = error.indexOf(':');
  final String code = split == -1 ? error : error.substring(0, split);
  final String detail = split == -1 ? '' : error.substring(split + 1).trim();
  final String suffix = detail.isEmpty ? error : detail;
  return switch (code) {
    'channelUnavailable' => l10n.susfsProbeError,
    'unknownArch' => l10n.fridaInstallUnknownArch,
    'downloadFailed' => l10n.fridaInstallDownloadFailed(suffix),
    'decompressFailed' || 'notElf' => l10n.fridaInstallNotElf,
    'pushTimeout' => l10n.fridaInstallPushTimeout,
    'pushFailed' => l10n.fridaInstallPushFailed(suffix),
    _ => l10n.fridaInstallFailed(error),
  };
}

/// 写脚本 + 选目标 + 注入。
class _RunCard extends HookConsumerWidget {
  const _RunCard({required this.status});

  final FridaStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<String> draft = ref.watch(fridaScriptDraftProvider);
    final TextEditingController script = useTextEditingController();
    final TextEditingController target = useTextEditingController();
    final ValueNotifier<String> output = useState<String>('');
    final ValueNotifier<bool> busy = useState<bool>(false);
    // 从进程表里选中的 PID；手改目标名就作废，免得注入到别的进程。
    final ValueNotifier<String> pid = useState<String>('');

    useEffect(() {
      if (draft.hasValue && script.text.isEmpty) {
        script.text = draft.value!;
      }
      return null;
    }, <Object?>[draft.value]);

    Future<void> pickTarget() async {
      final FridaTarget? chosen = await showModalBottomSheet<FridaTarget>(
        context: context,
        showDragHandle: true,
        builder: (BuildContext sheetContext) => const _TargetPickerSheet(),
      );
      if (chosen == null || !context.mounted) return;
      target.text = chosen.name;
      pid.value = chosen.pid;
    }

    Future<void> launchTarget() async {
      if (busy.value) return;
      final String package = target.text.trim();
      if (package.isEmpty) {
        ToastMessage.show(l10n.fridaNeedTarget);
        return;
      }
      busy.value = true;
      try {
        final String result = await ref
            .read(fridaProbeProvider.notifier)
            .launch(package);
        if (context.mounted) ToastMessage.success(result);
      } catch (error) {
        if (context.mounted) ToastMessage.error('$error');
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    Future<void> run() async {
      if (busy.value) return;
      if (script.text.trim().isEmpty) {
        ToastMessage.show(l10n.fridaScriptEmpty);
        return;
      }
      if (target.text.trim().isEmpty) {
        ToastMessage.show(l10n.fridaNeedTarget);
        return;
      }
      final bool? ok = await _confirm(
        context,
        title: l10n.fridaConfirmTitle,
        body: l10n.fridaConfirmBody,
      );
      if (ok != true || !context.mounted) return;
      busy.value = true;
      try {
        final String result = await ref
            .read(fridaProbeProvider.notifier)
            .runScript(
              target: target.text,
              script: script.text,
              pid: pid.value,
            );
        if (context.mounted) output.value = result;
      } catch (error) {
        if (context.mounted) output.value = '$error';
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    return Container(
      padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 12.h),
      decoration: BoxDecoration(
        color: context.colorScheme.outline.withValues(
          alpha: context.isDark ? 0.28 : 0.12,
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.fridaRun,
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 8.h),
          TextField(
            controller: target,
            onChanged: (_) => pid.value = '',
            decoration: InputDecoration(
              labelText: l10n.fridaTarget,
              hintText: 'com.example.app',
              isDense: true,
              suffixIcon: IconButton(
                onPressed: busy.value ? null : pickTarget,
                icon: Icon(Icons.apps_rounded, size: 20.sp),
                tooltip: l10n.fridaPickTarget,
              ),
            ),
          ),
          Row(
            children: <Widget>[
              TextButton.icon(
                onPressed: busy.value ? null : launchTarget,
                icon: Icon(Icons.play_circle_outline_rounded, size: 18.sp),
                label: Text(
                  l10n.fridaLaunchApp,
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
            ],
          ),
          Row(
            children: <Widget>[
              TextButton(
                onPressed: () => script.text = fridaScriptTemplates['java']!,
                child: Text(
                  l10n.fridaTemplateJava,
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
              TextButton(
                onPressed: () => script.text = fridaScriptTemplates['native']!,
                child: Text(
                  l10n.fridaTemplateNative,
                  style: TextStyle(fontSize: 12.sp),
                ),
              ),
            ],
          ),
          TextField(
            controller: script,
            minLines: 8,
            maxLines: 16,
            style: TextStyle(fontSize: 11.5.sp, fontFamily: 'monospace'),
            decoration: InputDecoration(
              labelText: l10n.fridaScript,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
          SizedBox(height: 8.h),
          if (!status.canInject)
            _Hint(l10n.fridaInjectMissing)
          else
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: busy.value ? null : run,
                child: Text(l10n.fridaRun),
              ),
            ),
          if (output.value.isNotEmpty) ...<Widget>[
            SizedBox(height: 10.h),
            _OutputBox(title: l10n.fridaOutput, body: output.value),
          ],
        ],
      ),
    );
  }
}

/// 日志：按需拉一段，不常驻轮询。
class _LogCard extends HookConsumerWidget {
  const _LogCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ValueNotifier<String> logs = useState<String>('');
    final ValueNotifier<bool> busy = useState<bool>(false);

    Future<void> load() async {
      if (busy.value) return;
      busy.value = true;
      try {
        final String text = await ref.read(fridaProbeProvider.notifier).logs();
        if (context.mounted) logs.value = text;
      } catch (error) {
        if (context.mounted) logs.value = '$error';
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.fridaLogs,
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              onPressed: busy.value ? null : load,
              child: Text(
                l10n.fridaLoadLogs,
                style: TextStyle(fontSize: 12.sp),
              ),
            ),
          ],
        ),
        if (logs.value.isNotEmpty)
          _OutputBox(title: l10n.fridaLogs, body: logs.value),
      ],
    );
  }
}

/// 进程选择面板：列出设备上真实运行的应用进程，前台包排最前。
class _TargetPickerSheet extends HookConsumerWidget {
  const _TargetPickerSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AsyncSnapshot<List<FridaTarget>> snapshot = useFuture(
      useMemoized(() => ref.read(fridaProbeProvider.notifier).targets()),
    );

    return SafeArea(
      child: SizedBox(
        height: 420.h,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
              child: Text(
                l10n.fridaTargetsTitle,
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w700),
              ),
            ),
            if (snapshot.connectionState != ConnectionState.done)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (snapshot.hasError)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Text('${snapshot.error}'),
              )
            else if ((snapshot.data ?? const <FridaTarget>[]).isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Text(l10n.fridaNoTargets),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: snapshot.data!.length,
                  itemBuilder: (BuildContext context, int index) {
                    final FridaTarget item = snapshot.data![index];
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        item.foreground
                            ? Icons.play_circle_fill_rounded
                            : Icons.terminal_rounded,
                        size: 20.sp,
                        color: item.foreground
                            ? context.colorScheme.primary
                            : context.colorScheme.onSurfaceVariant,
                      ),
                      title: Text(item.name, style: TextStyle(fontSize: 13.sp)),
                      subtitle: Text(
                        item.foreground
                            ? '${item.pid} · ${l10n.fridaForeground}'
                            : item.pid,
                        style: TextStyle(fontSize: 11.sp),
                      ),
                      onTap: () => Navigator.of(context).pop(item),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OutputBox extends StatelessWidget {
  const _OutputBox({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Container(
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
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 12.sp,
      height: 1.55,
      color: context.colorScheme.onSurfaceVariant,
    ),
  );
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
            child: SelectableText(value, style: TextStyle(fontSize: 11.sp)),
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
  String? confirmLabel,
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
          child: Text(confirmLabel ?? l10n.fridaRun),
        ),
      ],
    ),
  );
}
