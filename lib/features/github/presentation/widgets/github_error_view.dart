import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/features/github/presentation/utils/github_failure_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// GitHub 页面统一的失败态：原因 + 重试。
class GithubErrorView extends StatelessWidget {
  const GithubErrorView({
    super.key,
    required this.error,
    required this.onRetry,
    this.compact = false,
    this.message,
  });

  final Object error;
  final VoidCallback onRetry;

  /// 覆盖默认文案；用于说明失败发生在哪一步（加载目录、提交等）。
  final String? message;

  /// 嵌入列表或卡片时用紧凑版，不占满整屏。
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final String text = message ?? githubFailureText(context.l10n, error);

    final Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          Icons.cloud_off_rounded,
          size: compact ? 26.sp : 40.sp,
          color: scheme.error.withValues(alpha: 0.78),
        ),
        SizedBox(height: compact ? 8.h : 14.h),
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compact ? 12.sp : 13.sp,
            height: 1.5,
            color: scheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: compact ? 4.h : 8.h),
        TextButton.icon(
          onPressed: onRetry,
          icon: Icon(Icons.refresh_rounded, size: 17.sp),
          label: Text(context.l10n.githubRetry),
        ),
      ],
    );

    if (compact) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
        child: content,
      );
    }
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 460),
          child: content,
        ),
      ),
    );
  }
}
