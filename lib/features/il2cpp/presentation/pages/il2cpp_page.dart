import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/features/il2cpp/presentation/providers/il2cpp_provider.dart';
import 'package:Aisupass/features/il2cpp/presentation/widgets/il2cpp_app_sheet.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// IL2CPP Dumper：选应用 → 探测 APK → dump/搜索元数据。
///
/// 与对话里的 il2cpp_* 工具共用同一个 analyzer，选择会持久化。
class Il2CppPage extends HookConsumerWidget {
  const Il2CppPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final String target = ref.watch(il2CppTargetProvider).value ?? '';
    final List<Il2CppAppChoice> choices =
        ref.watch(il2CppAppChoicesProvider).value ?? const <Il2CppAppChoice>[];
    String labelOf(String package) {
      for (final Il2CppAppChoice app in choices) {
        if (app.package == package) return app.label;
      }
      return package;
    }

    final ValueNotifier<Map<String, Object?>?> result =
        useState<Map<String, Object?>?>(null);
    final ValueNotifier<bool> busy = useState<bool>(false);
    final ValueNotifier<String?> error = useState<String?>(null);
    final TextEditingController search = useTextEditingController();
    final ValueNotifier<Map<String, Object?>?> searchResult =
        useState<Map<String, Object?>?>(null);

    Future<void> probe(String package) async {
      if (package.isEmpty || busy.value) return;
      busy.value = true;
      error.value = null;
      searchResult.value = null;
      try {
        final Map<String, Object?> probed = await ref
            .read(il2CppAnalyzerProvider)
            .probe(package);
        if (!context.mounted) return;
        result.value = probed;
        if (probed['metadata'] == null) {
          error.value =
              '${probed['error'] ?? 'metadataUnavailable'}'
              '${probed['detail'] == null ? '' : ': ${probed['detail']}'}';
        }
      } catch (failure) {
        if (context.mounted) error.value = '$failure';
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    Future<void> pickApp() async {
      final String? picked = await showIl2CppAppSheet(context);
      if (picked == null || !context.mounted) return;
      await ref.read(il2CppTargetProvider.notifier).select(picked);
      result.value = null;
      await probe(picked);
    }

    Future<void> runSearch() async {
      final String query = search.text.trim();
      if (query.isEmpty) return;
      try {
        final Map<String, Object?> found = await ref
            .read(il2CppAnalyzerProvider)
            .search(query: query);
        if (context.mounted) searchResult.value = found;
      } catch (failure) {
        if (context.mounted) error.value = '$failure';
      }
    }

    Future<void> showDump() async {
      try {
        final Map<String, Object?> dump = await ref
            .read(il2CppAnalyzerProvider)
            .dump(limit: 1500, includeFields: true);
        if (!context.mounted) return;
        await showDialog<void>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: Text(l10n.il2cppDumpTitle),
            content: SizedBox(
              width: double.maxFinite,
              height: 460.h,
              child: SingleChildScrollView(
                child: SelectableText(
                  _dumpText(dump),
                  style: TextStyle(fontSize: 11.sp, height: 1.45),
                ),
              ),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.il2cppClose),
              ),
            ],
          ),
        );
      } catch (failure) {
        if (context.mounted) error.value = '$failure';
      }
    }

    useEffect(() {
      if (target.isNotEmpty && result.value == null && !busy.value) {
        probe(target);
      }
      return null;
    }, <Object?>[target]);

    final Map<String, Object?>? metadata =
        result.value?['metadata'] as Map<String, Object?>?;
    final Map<String, Object?>? lib =
        result.value?['lib'] as Map<String, Object?>?;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.il2cppTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
        children: <Widget>[
          Text(
            l10n.il2cppIntro,
            style: TextStyle(
              fontSize: 12.sp,
              height: 1.55,
              color: scheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 12.h),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: target.isEmpty
                ? Icon(Icons.android_rounded, size: 26.sp)
                : Il2CppAppIcon(package: target, size: 30),
            title: Text(
              target.isEmpty ? l10n.il2cppNoTarget : labelOf(target),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13.sp),
            ),
            subtitle: Text(
              target.isEmpty ? l10n.il2cppPickApp : target,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.sp),
            ),
            trailing: Icon(Icons.chevron_right_rounded, size: 20.sp),
            onTap: pickApp,
          ),
          Row(
            children: <Widget>[
              FilledButton.icon(
                onPressed: target.isEmpty || busy.value
                    ? null
                    : () => probe(target),
                icon: busy.value
                    ? SizedBox(
                        width: 14.w,
                        height: 14.w,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.manage_search_rounded, size: 18.sp),
                label: Text(l10n.il2cppProbe),
              ),
              SizedBox(width: 10.w),
              if (metadata != null)
                OutlinedButton.icon(
                  onPressed: showDump,
                  icon: Icon(Icons.description_outlined, size: 18.sp),
                  label: Text(l10n.il2cppDump),
                ),
            ],
          ),
          if (error.value != null) ...<Widget>[
            SizedBox(height: 10.h),
            Text(
              error.value!,
              style: TextStyle(fontSize: 11.5.sp, color: scheme.error),
            ),
            if ('${result.value?['hint'] ?? ''}'.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 4.h),
                child: Text(
                  '${result.value!['hint']}',
                  style: TextStyle(
                    fontSize: 11.sp,
                    height: 1.45,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
          if (result.value != null) ...<Widget>[
            SizedBox(height: 14.h),
            _InfoCard(
              title: l10n.il2cppApk,
              lines: <String>[
                for (final Object? apk
                    in (result.value!['apks'] as List<Object?>? ??
                        const <Object?>[]))
                  if (apk is Map<String, Object?>)
                    '${apk['apk']}'
                        '${apk['metadataEntry'] == null ? '' : '  ✓ metadata'}'
                        '${apk['libEntry'] == null ? '' : '  ✓ libil2cpp'}',
              ],
            ),
            if (metadata != null)
              _InfoCard(
                title: l10n.il2cppMetadata,
                lines: <String>[
                  '${l10n.il2cppVersion}: ${metadata['metadataVersion']}',
                  '${l10n.il2cppTypes}: ${metadata['types']}',
                  '${l10n.il2cppMethods}: ${metadata['methods']}',
                  '${l10n.il2cppFields}: ${metadata['fields']}',
                  '${l10n.il2cppImages}: ${metadata['images']}',
                  if (metadata['imageNames'] is List<Object?>)
                    '${metadata['imageNames']}',
                ],
              ),
            if (lib != null)
              _InfoCard(
                title: l10n.il2cppLib,
                lines: <String>[
                  '${lib['entry']}',
                  '${l10n.il2cppCompressed}: ${lib['compressedBytes']}',
                  '${l10n.il2cppUncompressed}: ${lib['uncompressedBytes']}',
                ],
              ),
            if (metadata != null) ...<Widget>[
              SizedBox(height: 12.h),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: search,
                      decoration: InputDecoration(
                        hintText: l10n.il2cppSearchHint,
                        isDense: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      onSubmitted: (_) => runSearch(),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  FilledButton(
                    onPressed: runSearch,
                    child: Text(l10n.il2cppSearch),
                  ),
                ],
              ),
              if (searchResult.value != null) ...<Widget>[
                SizedBox(height: 10.h),
                Text(
                  '${l10n.il2cppMatched}: ${searchResult.value!['matched']}',
                  style: TextStyle(fontSize: 11.5.sp),
                ),
                for (final Object? item
                    in (searchResult.value!['results'] as List<Object?>? ??
                        const <Object?>[]))
                  if (item is Map<String, Object?>)
                    Padding(
                      padding: EdgeInsets.only(top: 4.h),
                      child: Text(
                        '${item['type']}'
                        '${item['methods'] == null ? '' : '\n    ${(item['methods'] as List<Object?>).join(', ')}'}',
                        style: TextStyle(
                          fontSize: 11.sp,
                          height: 1.4,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
              ],
            ],
          ],
        ],
      ),
    );
  }

  String _dumpText(Map<String, Object?> dump) {
    final StringBuffer buffer = StringBuffer();
    buffer.writeln('types: ${dump['matched']} (returned ${dump['returned']})');
    for (final Object? item
        in (dump['types'] as List<Object?>? ?? const <Object?>[])) {
      if (item is! Map<String, Object?>) continue;
      buffer.writeln();
      buffer.writeln('${item['type']}  ${item['token'] ?? ''}');
      for (final Object? method
          in (item['methods'] as List<Object?>? ?? const <Object?>[])) {
        buffer.writeln('  $method');
      }
    }
    return buffer.toString();
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.lines});

  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: scheme.outline.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700),
          ),
          SizedBox(height: 4.h),
          for (final String line in lines)
            Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Text(
                line,
                style: TextStyle(
                  fontSize: 10.5.sp,
                  height: 1.4,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
