import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 表单输入框的统一装饰，尺寸跟随界面缩放。
InputDecoration githubInputDecoration(
  BuildContext context, {
  required String hintText,
  String? labelText,
  String? errorText,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  final ColorScheme scheme = Theme.of(context).colorScheme;
  final bool isDark = Theme.of(context).brightness == Brightness.dark;
  final OutlineInputBorder border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12.r),
    borderSide: BorderSide(
      color: scheme.outline.withValues(alpha: isDark ? 0.28 : 0.16),
    ),
  );

  return InputDecoration(
    labelText: labelText,
    hintText: hintText,
    errorText: errorText,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: isDark
        ? scheme.onSurface.withValues(alpha: 0.04)
        : scheme.surfaceContainerHighest.withValues(alpha: 0.35),
    labelStyle: TextStyle(fontSize: 13.sp, color: scheme.onSurfaceVariant),
    hintStyle: TextStyle(
      fontSize: 13.sp,
      color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
    border: border,
    enabledBorder: border,
    focusedBorder: border.copyWith(
      borderSide: BorderSide(color: scheme.primary, width: 1.5),
    ),
    errorBorder: border.copyWith(
      borderSide: BorderSide(color: scheme.error, width: 1.2),
    ),
    focusedErrorBorder: border.copyWith(
      borderSide: BorderSide(color: scheme.error, width: 1.5),
    ),
  );
}
