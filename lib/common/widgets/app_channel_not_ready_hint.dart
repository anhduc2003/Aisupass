import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/routes/app_route.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

/// 「命令通道没连上」时的说明与出口。
///
/// SusFS / Frida 都要先有一条 ADB 或无线的 Stellar 通道；连不上时不能只说
/// 一句 `channel not ready` 就把人晾住——告诉他下一步该去哪里接。
class AppChannelNotReadyHint extends StatelessWidget {
  const AppChannelNotReadyHint({super.key, required this.message});

  /// 通道返回的原文，保留它，便于判断是没连上还是连上又断了。
  final String message;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SelectableText(
          message,
          style: TextStyle(
            fontSize: 12.sp,
            height: 1.5,
            color: scheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          l10n.channelNotReadyHint,
          style: TextStyle(
            fontSize: 12.5.sp,
            height: 1.55,
            color: scheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 10.h),
        FilledButton.tonalIcon(
          onPressed: () => context.go(AppRoute.home),
          icon: Icon(Icons.link_rounded, size: 18.sp),
          label: Text(l10n.channelOpenHome),
        ),
      ],
    );
  }
}
