import 'dart:convert';

/// 只有足够大的文件才做「疑似截断」检查，避免误伤小文件。
const int _guardMinBytes = 2048;
const int _guardMinLines = 20;

/// 新内容小于旧文件这个比例时，认为可能把读窗口当成了整个文件。
/// 20% 的缩水已足够触发；真正的批量删除需要显式 `allowShrink`。
const double _guardMaxKeepRatio = 0.8;

/// 检查 [newContent] 是否像 [oldContent] 的一个残缺副本。
///
/// 返回警告文案时调用方应拒绝覆盖；返回 null 表示大小变化正常。
/// 这个检查只依据字节数和行数，不尝试理解代码语义，因此真正的批量删除
/// 需要调用方显式传 `allowShrink: true`。
String? githubPartialOverwriteWarning({
  required String oldContent,
  required String newContent,
}) {
  if (oldContent.isEmpty) return null;
  final int oldBytes = utf8.encode(oldContent).length;
  if (oldBytes < _guardMinBytes) return null;
  final int oldLines = '\n'.allMatches(oldContent).length + 1;
  if (oldLines < _guardMinLines) return null;

  final int newBytes = utf8.encode(newContent).length;
  if (newBytes >= oldBytes * _guardMaxKeepRatio) return null;

  final int percent = (newBytes * 100 / oldBytes).round();
  return 'Refusing to replace an existing $oldLines-line file with $percent% '
      'of its bytes ($newBytes of $oldBytes). This usually means a truncated '
      'read window or a partial reconstruction was written as the whole file. '
      'Read the file until eof=true and send the complete content, use '
      'github_edit_file for targeted changes, or set allowShrink=true only for '
      'an intentional large deletion.';
}
