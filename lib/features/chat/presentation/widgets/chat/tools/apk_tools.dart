import 'dart:convert';

import 'package:Aisupass/features/apk/data/apk_inspector.dart';
import 'package:Aisupass/features/apk/presentation/providers/apk_provider.dart';
import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/presentation/widgets/chat/tools/tool_schema.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// APK 侦察工具：先分类目标，再把需要的文件取到设备可读路径。
///
/// 只做检查和取文件，不负责重建/签名；重建交给 Termux 里的 apktool、
/// zipalign、apksigner，由 skill 规定顺序与验证条件。
List<ChatToolDefinition> apkTools(Ref ref) => <ChatToolDefinition>[
  ChatToolDefinition(
    name: 'apk_inspect',
    description:
        'Inspect an installed app or APK path: list dex/native libs, ABIs, '
        'signature files, assets, detect Unity/Flutter/React-Native/Cordova '
        'and known packers. Call it before planning any patch so the layer is '
        'chosen from evidence, not from the app name.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'package': stringProperty(
          description: 'Android package name; ignored when apkPath is given.',
        ),
        'apkPath': stringProperty(
          description: 'Absolute APK path, e.g. /data/local/tmp/app.apk.',
        ),
        'filter': stringProperty(
          description: 'Only list entries matching this substring.',
        ),
      },
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        return jsonEncode(
          await ref
              .read(apkInspectorProvider)
              .inspect(
                package: stringArg(arguments, 'package'),
                apkPath: stringArg(arguments, 'apkPath'),
                filter: stringArg(arguments, 'filter'),
              ),
        );
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'apk_extract',
    description:
        'Extract one entry from an APK to a device path (default '
        '/data/local/tmp/<name>) so artifact/IL2CPP tools can read it. Use the '
        'exact entry name from apk_inspect. Nothing is decompiled here.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'package': stringProperty(description: 'Android package name.'),
        'apkPath': stringProperty(
          description: 'Absolute APK path instead of package.',
        ),
        'entry': stringProperty(
          description:
              'Exact entry, e.g. classes.dex or lib/arm64-v8a/libil2cpp.so.',
        ),
        'outputPath': stringProperty(
          description: 'Absolute destination; default /data/local/tmp/<name>.',
        ),
      },
      required: <String>['entry'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        return jsonEncode(
          await ref
              .read(apkInspectorProvider)
              .extractEntry(
                package: stringArg(arguments, 'package'),
                apkPath: stringArg(arguments, 'apkPath'),
                entry: requireString(arguments, 'entry'),
                outputPath: stringArg(arguments, 'outputPath'),
              ),
        );
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'apk_copy',
    description:
        'Copy the installed base APK to /data/local/tmp so device tools '
        '(apktool/jadx) can work on it. Returns the path and size; use '
        'apk_extract for single entries instead of copying the whole file.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'package': stringProperty(description: 'Android package name.'),
        'outputPath': stringProperty(
          description:
              'Absolute destination; default /data/local/tmp/<pkg>.apk.',
        ),
      },
      required: <String>['package'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        return jsonEncode(
          await ref
              .read(apkInspectorProvider)
              .copyApk(
                package: requireString(arguments, 'package'),
                outputPath: stringArg(arguments, 'outputPath'),
              ),
        );
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
];

String _describe(Object error) {
  if (error is ApkInspectorException) {
    return error.detail == null ? error.code : '${error.code}: ${error.detail}';
  }
  return '$error';
}
