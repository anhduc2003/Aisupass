import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/features/github/domain/models/github_repo.dart';
import 'package:Aisupass/features/github/presentation/utils/github_format.dart';
import 'package:Aisupass/features/github/presentation/utils/github_language_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 仓库列表卡片：名称、描述、语言与常用指标。
class GithubRepoCard extends StatelessWidget {
  const GithubRepoCard({super.key, required this.repo, required this.onTap});

  final GithubRepo repo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = context.isDark;
    final bool isDesktop = isDesktopPlatform;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(isDesktop ? 12 : 16.r),
        border: Border.all(
          color: scheme.outline.withValues(alpha: isDark ? 0.28 : 0.13),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14.w, 13.h, 10.w, 13.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 38.w,
                height: 38.w,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Icon(
                  repo.isFork
                      ? Icons.call_split_rounded
                      : Icons.folder_special_rounded,
                  size: 20.sp,
                  color: scheme.primary,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            repo.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        if (repo.isPrivate) ...<Widget>[
                          SizedBox(width: 6.w),
                          _Badge(
                            icon: Icons.lock_rounded,
                            label: context.l10n.githubPrivate,
                          ),
                        ],
                        if (repo.isArchived) ...<Widget>[
                          SizedBox(width: 6.w),
                          _Badge(
                            icon: Icons.archive_rounded,
                            label: context.l10n.githubArchived,
                          ),
                        ],
                      ],
                    ),
                    if (repo.description.trim().isNotEmpty) ...<Widget>[
                      SizedBox(height: 4.h),
                      Text(
                        repo.description.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          height: 1.45,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    SizedBox(height: 8.h),
                    Wrap(
                      spacing: 12.w,
                      runSpacing: 4.h,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        if (repo.language.isNotEmpty)
                          _Meta(
                            icon: Icons.circle,
                            iconColor: githubLanguageColor(
                              repo.language,
                              scheme.primary,
                            ),
                            iconSize: 8.sp,
                            label: repo.language,
                          ),
                        _Meta(icon: Icons.star_rounded, label: '${repo.stars}'),
                        _Meta(
                          icon: Icons.call_split_rounded,
                          label: '${repo.forks}',
                        ),
                        _Meta(
                          icon: Icons.schedule_rounded,
                          label: formatGithubRelativeTime(
                            context,
                            repo.pushedAt ?? repo.updatedAt,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 4.w),
              Padding(
                padding: EdgeInsets.only(top: 9.h),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 20.sp,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: scheme.onSurface.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 9.sp, color: scheme.onSurfaceVariant),
          SizedBox(width: 2.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 8.5.sp,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({
    required this.icon,
    required this.label,
    this.iconColor,
    this.iconSize,
  });

  final IconData icon;
  final String label;
  final Color? iconColor;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(
          icon,
          size: iconSize ?? 13.sp,
          color: iconColor ?? scheme.onSurfaceVariant.withValues(alpha: 0.8),
        ),
        SizedBox(width: 3.w),
        Text(
          label,
          style: TextStyle(fontSize: 10.5.sp, color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
