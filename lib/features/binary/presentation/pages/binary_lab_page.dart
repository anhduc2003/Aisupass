import 'dart:convert';

import 'package:Aisupass/common/widgets/loading.dart';
import 'package:Aisupass/common/widgets/toast.dart';
import 'package:Aisupass/core/extensions/context_extensions.dart';
import 'package:Aisupass/core/utils/platform.dart';
import 'package:Aisupass/features/binary/domain/models/artifact_codecs.dart';
import 'package:Aisupass/features/binary/presentation/providers/artifact_provider.dart';
import 'package:Aisupass/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 文件分析台：读写设备上的 .so / .lua / 资源文件，不依赖外部工具。
///
/// 所有动作都走与 AI 相同的 ArtifactAnalyzer，界面和助手看到的是同一份事实。
class BinaryLabPage extends HookConsumerWidget {
  const BinaryLabPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final bool isDesktop = isDesktopPlatform;
    final TextEditingController path = useTextEditingController();
    final TextEditingController pattern = useTextEditingController();
    final TextEditingController offset = useTextEditingController(text: '0');
    final TextEditingController length = useTextEditingController(text: '256');
    final TextEditingController bytes = useTextEditingController();
    final TextEditingController key = useTextEditingController();
    final ValueNotifier<String> scheme = useState<String>('auto');
    final ValueNotifier<bool> busy = useState<bool>(false);
    final ValueNotifier<String> output = useState<String>('');
    final TextEditingController editor = useTextEditingController();

    Future<void> run(Future<String> Function() action) async {
      if (busy.value) return;
      if (path.text.trim().isEmpty) {
        ToastMessage.show(l10n.binaryLabNeedPath);
        return;
      }
      busy.value = true;
      try {
        output.value = await action();
      } catch (error) {
        output.value = '$error';
      } finally {
        if (context.mounted) busy.value = false;
      }
    }

    String pretty(Map<String, Object?> value) =>
        const JsonEncoder.withIndent('  ').convert(value);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.binaryLabTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 820 : double.infinity,
          ),
          child: ListView(
            padding: isDesktop
                ? const EdgeInsets.fromLTRB(28, 16, 28, 28)
                : EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 96.h),
            children: <Widget>[
              TextField(
                controller: path,
                decoration: InputDecoration(
                  labelText: l10n.binaryLabPath,
                  hintText: '/data/app/…/lib/arm64/libgame.so',
                  isDense: true,
                  prefixIcon: Icon(Icons.terminal_rounded, size: 20.sp),
                ),
              ),
              SizedBox(height: 10.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 6.h,
                children: <Widget>[
                  FilledButton(
                    onPressed: busy.value
                        ? null
                        : () => run(
                            () async => pretty(
                              await ref
                                  .read(artifactAnalyzerProvider)
                                  .probe(path.text.trim()),
                            ),
                          ),
                    child: Text(l10n.binaryLabProbe),
                  ),
                  OutlinedButton(
                    onPressed: busy.value
                        ? null
                        : () => run(
                            () async => pretty(
                              await ref
                                  .read(artifactAnalyzerProvider)
                                  .strings(
                                    path.text.trim(),
                                    pattern: pattern.text,
                                  ),
                            ),
                          ),
                    child: Text(l10n.binaryLabStrings),
                  ),
                  OutlinedButton(
                    onPressed: busy.value
                        ? null
                        : () => run(
                            () async => pretty(
                              await ref
                                  .read(artifactAnalyzerProvider)
                                  .disassemble(
                                    path.text.trim(),
                                    offset: int.tryParse(offset.text) ?? 0,
                                    count:
                                        (int.tryParse(length.text) ?? 256) ~/ 4,
                                  ),
                            ),
                          ),
                    child: Text(l10n.binaryLabDisasm),
                  ),
                  OutlinedButton(
                    onPressed: busy.value
                        ? null
                        : () => run(
                            () async => pretty(
                              await ref
                                  .read(artifactAnalyzerProvider)
                                  .hexRead(
                                    path.text.trim(),
                                    offset: int.tryParse(offset.text) ?? 0,
                                    length: int.tryParse(length.text) ?? 256,
                                  ),
                            ),
                          ),
                    child: Text(l10n.binaryLabHex),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: pattern,
                      decoration: InputDecoration(
                        labelText: l10n.binaryLabPattern,
                        isDense: true,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  SizedBox(
                    width: 96.w,
                    child: TextField(
                      controller: offset,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.binaryLabOffset,
                        isDense: true,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  SizedBox(
                    width: 96.w,
                    child: TextField(
                      controller: length,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.binaryLabLength,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: bytes,
                      decoration: InputDecoration(
                        labelText: l10n.binaryLabBytes,
                        hintText: '90 90',
                        isDense: true,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  OutlinedButton(
                    onPressed: busy.value
                        ? null
                        : () => run(
                            () async => pretty(
                              await ref
                                  .read(artifactAnalyzerProvider)
                                  .patch(
                                    path.text.trim(),
                                    offset: int.tryParse(offset.text) ?? 0,
                                    bytes: bytes.text,
                                  ),
                            ),
                          ),
                    child: Text(l10n.binaryLabPatch),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                children: <Widget>[
                  DropdownButton<String>(
                    value: scheme.value,
                    onChanged: (String? value) =>
                        scheme.value = value ?? 'auto',
                    items: artifactSchemes
                        .map(
                          (String item) => DropdownMenuItem<String>(
                            value: item,
                            child: Text(item),
                          ),
                        )
                        .toList(growable: false),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: TextField(
                      controller: key,
                      decoration: InputDecoration(
                        labelText: l10n.binaryLabKey,
                        hintText: '2dxLua / 0x… / text:…',
                        isDense: true,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  FilledButton.tonal(
                    onPressed: busy.value
                        ? null
                        : () => run(
                            () async => pretty(
                              await ref
                                  .read(artifactAnalyzerProvider)
                                  .decode(
                                    path.text.trim(),
                                    scheme: scheme.value,
                                    key: key.text,
                                  ),
                            ),
                          ),
                    child: Text(l10n.binaryLabDecode),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: <Widget>[
                  OutlinedButton(
                    onPressed: busy.value
                        ? null
                        : () => run(() async {
                            final Map<String, Object?> result = await ref
                                .read(artifactAnalyzerProvider)
                                .readText(path.text.trim());
                            editor.text = '${result['text'] ?? ''}';
                            return pretty(result);
                          }),
                    child: Text(l10n.binaryLabTextLoad),
                  ),
                  SizedBox(width: 8.w),
                  OutlinedButton(
                    onPressed: busy.value
                        ? null
                        : () => run(
                            () async => pretty(
                              await ref
                                  .read(artifactAnalyzerProvider)
                                  .writeText(path.text.trim(), editor.text),
                            ),
                          ),
                    child: Text(l10n.binaryLabTextSave),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              TextField(
                controller: editor,
                minLines: 6,
                maxLines: 18,
                style: TextStyle(fontSize: 11.5.sp, fontFamily: 'monospace'),
                decoration: InputDecoration(
                  labelText: l10n.binaryLabEditor,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              SizedBox(height: 12.h),
              if (busy.value) const Loading(),
              if (output.value.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: context.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: SelectableText(
                    output.value,
                    style: TextStyle(
                      fontSize: 11.sp,
                      height: 1.45,
                      fontFamily: 'monospace',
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
