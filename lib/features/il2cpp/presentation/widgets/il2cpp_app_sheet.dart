import 'dart:typed_data';

import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/features/il2cpp/presentation/providers/il2cpp_provider.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 选择要分析的已安装应用；返回包名。
Future<String?> showIl2CppAppSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext context) => const _AppSheet(),
  );
}

/// 应用图标：原生目录没有图标时退回默认 Android 图标。
class Il2CppAppIcon extends ConsumerWidget {
  const Il2CppAppIcon({super.key, required this.package, this.size = 28});

  final String package;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<Uint8List?> icon = ref.watch(appIconProvider(package));
    final Uint8List? bytes = icon.value;
    if (bytes == null) {
      return Icon(
        Icons.android_rounded,
        size: size * 0.72,
        color: context.colorScheme.onSurfaceVariant,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: Image.memory(
        bytes,
        width: size,
        height: size,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      ),
    );
  }
}

class _AppSheet extends HookConsumerWidget {
  const _AppSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final ValueNotifier<String> search = useState<String>('');
    final AsyncValue<List<Il2CppAppChoice>> apps = ref.watch(
      il2CppAppChoicesProvider,
    );
    final String query = search.value.trim().toLowerCase();

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.78,
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
          ),
          padding: EdgeInsets.fromLTRB(18.w, 14.h, 18.w, 14.h),
          child: Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 38.w,
                    height: 3.5.h,
                    margin: EdgeInsets.only(bottom: 12.h),
                    decoration: BoxDecoration(
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(3.r),
                    ),
                  ),
                ),
                Text(
                  l10n.il2cppAppsTitle,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: scheme.onSurface,
                  ),
                ),
                SizedBox(height: 10.h),
                TextField(
                  onChanged: (String value) => search.value = value,
                  decoration: InputDecoration(
                    hintText: l10n.il2cppAppsSearch,
                    prefixIcon: Icon(Icons.search_rounded, size: 19.sp),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Expanded(
                  child: apps.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (Object error, StackTrace stackTrace) => Center(
                      child: Text(
                        l10n.il2cppAppsFailed,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.sp),
                      ),
                    ),
                    data: (List<Il2CppAppChoice> items) {
                      final List<Il2CppAppChoice> filtered = query.isEmpty
                          ? items
                          : items
                                .where(
                                  (Il2CppAppChoice app) =>
                                      app.package.toLowerCase().contains(
                                        query,
                                      ) ||
                                      app.label.toLowerCase().contains(query),
                                )
                                .toList(growable: false);
                      if (filtered.isEmpty) {
                        return Center(
                          child: Text(
                            l10n.il2cppAppsEmpty,
                            style: TextStyle(fontSize: 12.sp),
                          ),
                        );
                      }
                      return ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Il2CppAppChoice app = filtered[index];
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: SizedBox(
                              width: 34.w,
                              child: Center(
                                child: Il2CppAppIcon(
                                  package: app.package,
                                  size: 30,
                                ),
                              ),
                            ),
                            title: Text(
                              app.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 13.sp),
                            ),
                            subtitle: Text(
                              app.package,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 10.5.sp),
                            ),
                            onTap: () => Navigator.of(context).pop(app.package),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
