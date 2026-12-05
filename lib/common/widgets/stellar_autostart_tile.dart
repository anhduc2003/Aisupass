import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/providers/stellar_autostart_provider.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Stellar 卡片底部的「开机自启」开关。
///
/// 写的是 `/data/adb/service.d` 里的 root 脚本：装一次之后，手机重启也不再
/// 需要重新配无线调试，命令通道由脚本自己拉起。
class StellarAutostartTile extends ConsumerWidget {
  const StellarAutostartTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!isAndroidPlatform) return const SizedBox.shrink();

    final AppLocalizations l10n = context.l10n;
    final ColorScheme colors = context.colorScheme;
    final StellarAutostartState state = ref.watch(stellarAutostartProvider);
    final bool isDesktop = isDesktopPlatform;
    final bool? installed = state.installed;

    Future<void> toggle(bool enabled) async {
      final String? error = await ref
          .read(stellarAutostartProvider.notifier)
          .setEnabled(enabled);
      if (!context.mounted) return;
      if (error == null) {
        ToastMessage.success(
          enabled
              ? l10n.stellarAutostartInstalled
              : l10n.stellarAutostartRemoved,
        );
      } else {
        ToastMessage.error(_errorText(l10n, error));
      }
    }

    return Padding(
      padding: EdgeInsets.only(top: isDesktop ? 10 : 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.stellarAutostartTitle,
                  style: TextStyle(
                    fontSize: isDesktop ? 12.5 : 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: colors.onSurface,
                  ),
                ),
                SizedBox(height: isDesktop ? 2 : 2.h),
                Text(
                  state.error == null
                      ? l10n.stellarAutostartHint
                      : _errorText(l10n, state.error!),
                  style: TextStyle(
                    fontSize: isDesktop ? 10.5 : 10.5.sp,
                    height: 1.35,
                    color: state.error == null
                        ? colors.onSurfaceVariant.withValues(alpha: 0.8)
                        : colors.error,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Transform.scale(
            scale: 0.85,
            child: Switch(
              value: installed ?? false,
              onChanged: state.busy || installed == null
                  ? null
                  : (bool value) => toggle(value),
            ),
          ),
        ],
      ),
    );
  }

  String _errorText(AppLocalizations l10n, String error) =>
      error == 'channelUnavailable'
      ? l10n.stellarAutostartNoChannel
      : l10n.stellarAutostartFailed(error);
}
