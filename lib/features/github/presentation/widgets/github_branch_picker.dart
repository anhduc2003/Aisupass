import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/features/github/domain/models/github_branch.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 分支下拉选择器，Files 与 Commits 页共用。
class GithubBranchPicker extends StatelessWidget {
  const GithubBranchPicker({
    super.key,
    required this.value,
    required this.branches,
    required this.onChanged,
    this.loading = false,
  });

  final String value;
  final List<GithubBranch> branches;
  final ValueChanged<String> onChanged;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final String label = value.isEmpty ? context.l10n.githubBranch : value;
    final List<String> names = <String>[
      if (value.isNotEmpty &&
          !branches.any((GithubBranch b) => b.name == value))
        value,
      for (final GithubBranch branch in branches) branch.name,
    ];

    return PopupMenuButton<String>(
      tooltip: context.l10n.githubBranchTooltip,
      enabled: !loading && names.isNotEmpty,
      onSelected: onChanged,
      color: scheme.surface,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.r),
        side: BorderSide(color: scheme.outline.withValues(alpha: 0.24)),
      ),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        for (final String name in names)
          PopupMenuItem<String>(
            value: name,
            height: 38.h,
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 20.w,
                  child: name == value
                      ? Icon(
                          Icons.check_rounded,
                          size: 15.sp,
                          color: scheme.primary,
                        )
                      : null,
                ),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      fontWeight: name == value
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Container(
        constraints: BoxConstraints(maxWidth: 210.w),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: scheme.onSurface.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(9.r),
          border: Border.all(color: scheme.outline.withValues(alpha: 0.18)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.call_split_rounded,
              size: 14.sp,
              color: scheme.onSurfaceVariant,
            ),
            SizedBox(width: 5.w),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
            SizedBox(width: 3.w),
            if (loading)
              SizedBox(
                width: 12.w,
                height: 12.w,
                child: CircularProgressIndicator(strokeWidth: 1.6),
              )
            else
              Icon(
                Icons.arrow_drop_down_rounded,
                size: 17.sp,
                color: scheme.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }
}
