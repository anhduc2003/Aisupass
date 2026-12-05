import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/features/binary/presentation/providers/artifact_provider.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Toolchain cho Java / C++ / Rust：只看真实版本，缺的通过 Termux 包管理器装。
///
/// 编译器不在 APK 里：JDK 约 100 MB、Rust 工具链数百 MB，而且 NDK 是交叉
/// 编译链，跑不了宿主编译器。这里负责把「有什么、缺什么、装什么」讲清楚，
/// 安装动作交回 Termux 的签名包。
class ToolchainPage extends HookConsumerWidget {
  const ToolchainPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final bool isDesktop = isDesktopPlatform;
    final AsyncValue<Map<String, Object?>> snapshot = ref.watch(
      languageToolchainsProvider,
    );
    final ValueNotifier<bool> busy = useState<bool>(false);

    Future<void> install(String tool) async {
      if (busy.value) return;
      busy.value = true;
      try {
        final Map<String, Object?> result = await ref
            .read(artifactAnalyzerProvider)
            .toolchainEnsure(<String>[tool], install: true);
        final List<Object?> installed =
            (result['installed'] as List<Object?>?) ?? const <Object?>[];
        if (!context.mounted) return;
        if (installed.contains(tool)) {
          ToastMessage.success(l10n.toolchainInstalled(tool));
        } else if (result['reason'] == 'termuxMissing') {
          ToastMessage.error(l10n.toolchainNoTermux);
        } else {
          ToastMessage.error(l10n.toolchainInstallFailed);
        }
        ref.invalidate(languageToolchainsProvider);
      } catch (error) {
        if (context.mounted) ToastMessage.error('$error');
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    final Map<String, Object?> tools =
        (snapshot.value?['tools'] as Map<String, Object?>?) ??
        const <String, Object?>{};
    String versionOf(String tool) {
      final Map<String, Object?>? info = tools[tool] as Map<String, Object?>?;
      if (info == null || info['available'] != true) return '';
      final String version = '${info['version'] ?? ''}'.trim();
      return version.isEmpty ? '${info['path'] ?? ''}'.trim() : version;
    }

    final List<({String title, List<String> tools})> groups =
        <({String title, List<String> tools})>[
          (
            title: l10n.toolchainJava,
            tools: <String>['java', 'javac', 'gradle'],
          ),
          (
            title: l10n.toolchainCpp,
            tools: <String>['clang++', 'g++', 'cmake', 'make'],
          ),
          (title: l10n.toolchainRust, tools: <String>['rustc', 'cargo']),
        ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.toolchainTitle),
        actions: <Widget>[
          IconButton(
            onPressed: () => ref.invalidate(languageToolchainsProvider),
            icon: Icon(Icons.refresh_rounded, size: 22.sp),
            tooltip: l10n.toolchainRefresh,
          ),
          SizedBox(width: 6.w),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 760 : double.infinity,
          ),
          child: ListView(
            padding: isDesktop
                ? const EdgeInsets.fromLTRB(28, 16, 28, 28)
                : EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 96.h),
            children: <Widget>[
              Text(
                l10n.toolchainNote,
                style: TextStyle(
                  fontSize: 12.sp,
                  height: 1.5,
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 12.h),
              if (snapshot.isLoading && !snapshot.hasValue)
                const Center(child: CircularProgressIndicator())
              else if (snapshot.hasError)
                Text('${snapshot.error}')
              else
                for (final ({String title, List<String> tools}) group in groups)
                  Card(
                    margin: EdgeInsets.only(bottom: 12.h),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 10.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            group.title,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 6.h),
                          for (final String tool in group.tools)
                            Row(
                              children: <Widget>[
                                SizedBox(
                                  width: 96.w,
                                  child: Text(
                                    tool,
                                    style: TextStyle(fontSize: 12.sp),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    versionOf(tool).isEmpty
                                        ? l10n.toolchainMissing
                                        : versionOf(tool),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: versionOf(tool).isEmpty
                                          ? context.colorScheme.error
                                          : context
                                                .colorScheme
                                                .onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                if (versionOf(tool).isEmpty)
                                  TextButton(
                                    onPressed: busy.value
                                        ? null
                                        : () => install(tool),
                                    child: Text(
                                      l10n.toolchainInstall,
                                      style: TextStyle(fontSize: 11.sp),
                                    ),
                                  ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
