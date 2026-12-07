import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// 相对时间，按分钟 / 小时 / 天 / 月 / 年给出紧凑文案。
String formatGithubRelativeTime(BuildContext context, DateTime? time) {
  final AppLocalizations l10n = context.l10n;
  if (time == null) return l10n.githubTimeUnknown;

  final Duration diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return l10n.githubTimeJustNow;
  if (diff.inMinutes < 60) return l10n.githubTimeMinutes(diff.inMinutes);
  if (diff.inHours < 24) return l10n.githubTimeHours(diff.inHours);
  if (diff.inDays < 30) return l10n.githubTimeDays(diff.inDays);
  if (diff.inDays < 365) return l10n.githubTimeMonths(diff.inDays ~/ 30);
  return l10n.githubTimeYears(diff.inDays ~/ 365);
}

/// 仓库体积，接口单位是 KB。
String formatGithubRepoSize(int sizeKb) {
  if (sizeKb < 1024) return '$sizeKb KB';
  return '${(sizeKb / 1024).toStringAsFixed(1)} MB';
}

/// 文件体积，接口单位是字节。
String formatGithubFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) {
    return '${(bytes / 1024).toStringAsFixed(1)} KB';
  }
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// 24 小时制时间，用于限流重置提示。
String formatGithubClock(DateTime time) {
  final String hour = time.hour.toString().padLeft(2, '0');
  final String minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
