import 'dart:convert';

import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/presentation/widgets/chat/tools/tool_schema.dart';
import 'package:Aisupass/features/il2cpp/data/datasources/app_catalog.dart';
import 'package:Aisupass/features/il2cpp/data/il2cpp_analyzer.dart';
import 'package:Aisupass/features/il2cpp/presentation/providers/il2cpp_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 没有选中 IL2CPP 目标时保留的工具：只够回答「选了什么」和按用户要求
/// 浏览已安装应用，不足以让模型自己找 libil2cpp.so 或 dump 元数据。
const Set<String> _targetScopedIl2CppTools = <String>{
  'il2cpp_probe',
  'il2cpp_dump',
  'il2cpp_search',
  'il2cpp_metadata_strings',
  'il2cpp_elf_symbols',
  'il2cpp_disassemble',
};

/// IL2CPP 分析工具：先选应用，再探测、dump、搜索和反汇编。
///
/// 包名可以每次显式传入，也可以沿用上次在页面/对话里选中的目标；
/// 所有文件都从设备上的 APK 读取，不经过外部服务。
///
/// 工具列表跟着目标 chip 走：没有目标时不提供会搜索库或 dump 的工具，
/// 模型只能先请用户选应用，不能擅自对某个包做分析。
List<ChatToolDefinition> il2CppTools(
  Ref ref, {
  required bool hasSelectedTarget,
}) {
  final List<ChatToolDefinition> tools = <ChatToolDefinition>[
  ChatToolDefinition(
    name: 'il2cpp_apps',
    description:
        'List installed third-party apps (package name + APK path) only when '
        'the user explicitly asks to browse them or names an app loosely. '
        'Never call it just because no target is selected; ask the user to pick '
        'the app chip first. Filter with `query` when the name is vague.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'query': stringProperty(
          description: 'Optional substring of the package name or APK path.',
        ),
      },
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final Map<String, Object?> result = await ref
            .read(il2CppAnalyzerProvider)
            .listApps(
              query: stringArg(arguments, 'query'),
              limit: intArg(arguments, 'limit', fallback: 60) ?? 60,
            );
        return jsonEncode(result);
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'il2cpp_status',
    description:
        'Report which app is selected as the IL2CPP target and whether it has '
        'already been probed. Call it when the user says "this app" or when '
        'you are unsure which package the chat is working on.',
    parameters: objectSchema(properties: <String, dynamic>{}),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final String selected = await ref.read(il2CppTargetProvider.future);
        final Il2CppAnalyzer analyzer = ref.read(il2CppAnalyzerProvider);
        String? label;
        if (selected.isNotEmpty) {
          try {
            final List<InstalledApp> apps = await ref.read(
              installedAppsProvider.future,
            );
            for (final InstalledApp app in apps) {
              if (app.package == selected) {
                label = app.label;
                break;
              }
            }
          } catch (_) {
            // 原生目录不可用时只返回包名。
          }
        }
        return jsonEncode(<String, Object?>{
          'selectedPackage': selected.isEmpty ? null : selected,
          'selectedLabel': label,
          'probed': analyzer.sessionSnapshot(selected) != null,
          if (selected.isNotEmpty)
            'session': analyzer.sessionSnapshot(selected),
          'hint': selected.isEmpty
              ? 'No app selected. Ask the user to pick one with the IL2CPP '
                    'chip or give the package name. Do not list installed '
                    'apps, probe APKs or dump metadata on your own.'
              : 'Use this package for il2cpp_probe/dump/search. Pass package '
                    'explicitly only when working on a different app.',
        });
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'il2cpp_probe',
    description:
        'Inspect one installed app for IL2CPP: reads pm path and the APK '
        'central directory, finds libil2cpp.so plus global-metadata.dat, '
        'parses the metadata header and returns type/method/field counts. '
        'Call this first; it also remembers the package for later tools.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'package': stringProperty(
          description:
              'Android package name; defaults to the app selected in the '
              'chat composer.',
        ),
      },
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final String package = await _resolvePackage(ref, arguments);
        final Map<String, Object?> result = await ref
            .read(il2CppAnalyzerProvider)
            .probe(package);
        await ref.read(il2CppTargetProvider.notifier).select(package);
        return jsonEncode(result);
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'il2cpp_dump',
    description:
        'Dump IL2CPP types with their methods and (optionally) fields. Pass a '
        '`filter` substring (type/namespace) to keep the result focused; the '
        'full table can be huge. Returns token, method parameter counts and '
        'truncation markers.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'package': stringProperty(
          description: 'Defaults to the last probed/selected package.',
        ),
        'filter': stringProperty(
          description: 'Case-insensitive substring of the type full name.',
        ),
        'includeFields': boolProperty(
          description: 'Include field names for each matching type.',
        ),
        'limit': intProperty(
          description: 'Types to return (default 150, max 5000).',
          minimum: 1,
          maximum: 5000,
        ),
      },
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final String package = await _resolvePackage(ref, arguments);
        final Map<String, Object?> result = await ref
            .read(il2CppAnalyzerProvider)
            .dump(
              package: package,
              filter: stringArg(arguments, 'filter'),
              includeFields: boolArg(
                arguments,
                'includeFields',
                fallback: false,
              ),
              limit: intArg(arguments, 'limit', fallback: 150) ?? 150,
            );
        return jsonEncode(result);
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'il2cpp_search',
    description:
        'Search type names and method names in the parsed IL2CPP metadata. '
        'Use it to locate a class or a suspicious routine (decrypt, login, '
        'verify, token) before dumping or disassembling.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'package': stringProperty(
          description: 'Defaults to the last probed/selected package.',
        ),
        'query': stringProperty(description: 'Case-insensitive name fragment.'),
        'limit': intProperty(
          description: 'Matches to return (default 60, max 500).',
          minimum: 1,
          maximum: 500,
        ),
      },
      required: <String>['query'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final String package = await _resolvePackage(ref, arguments);
        final Map<String, Object?> result = await ref
            .read(il2CppAnalyzerProvider)
            .search(
              package: package,
              query: requireString(arguments, 'query'),
              limit: intArg(arguments, 'limit', fallback: 60) ?? 60,
            );
        return jsonEncode(result);
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'il2cpp_metadata_strings',
    description:
        'Read string literals from global-metadata.dat, optionally filtered. '
        'When the metadata is encrypted the tool falls back to scanning '
        'printable strings and says so.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'package': stringProperty(
          description: 'Defaults to the last probed/selected package.',
        ),
        'query': stringProperty(description: 'Case-insensitive substring.'),
        'limit': intProperty(
          description: 'Values to return (default 60, max 2000).',
          minimum: 1,
          maximum: 2000,
        ),
      },
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final String package = await _resolvePackage(ref, arguments);
        final Map<String, Object?> result = await ref
            .read(il2CppAnalyzerProvider)
            .metadataStrings(
              package: package,
              query: stringArg(arguments, 'query'),
              limit: intArg(arguments, 'limit', fallback: 60) ?? 60,
            );
        return jsonEncode(result);
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'il2cpp_elf_symbols',
    description:
        'List function symbols in the extracted libil2cpp.so. Use it to find '
        'il2cpp_* exports, custom decryptors or loader hooks; an empty result '
        'means the library is stripped.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'package': stringProperty(
          description: 'Defaults to the last probed/selected package.',
        ),
        'query': stringProperty(
          description: 'Case-insensitive symbol substring (default il2cpp).',
        ),
        'limit': intProperty(
          description: 'Symbols to return (default 60, max 300).',
          minimum: 1,
          maximum: 300,
        ),
      },
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final String package = await _resolvePackage(ref, arguments);
        final String query = stringArg(arguments, 'query');
        final Map<String, Object?> result = await ref
            .read(il2CppAnalyzerProvider)
            .elfSymbols(
              package: package,
              query: query.isEmpty ? 'il2cpp' : query,
              limit: intArg(arguments, 'limit', fallback: 60) ?? 60,
            );
        return jsonEncode(result);
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ChatToolDefinition(
    name: 'il2cpp_disassemble',
    description:
        'Disassemble ARM64 code inside libil2cpp.so by symbol name or by '
        'virtual address (hex). Returns addresses, raw words and decoded '
        'instructions. Extract the library once with il2cpp_elf_symbols '
        'before using addresses.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'package': stringProperty(
          description: 'Defaults to the last probed/selected package.',
        ),
        'symbol': stringProperty(
          description: 'Exact function name from il2cpp_elf_symbols.',
        ),
        'address': stringProperty(
          description: 'Virtual address in hex, e.g. 0x1a2b3c4.',
        ),
        'count': intProperty(
          description: 'Instructions to decode (default 60, max 600).',
          minimum: 1,
          maximum: 600,
        ),
      },
    ),
    execute: (Map<String, dynamic> arguments) async {
      try {
        final String package = await _resolvePackage(ref, arguments);
        final Map<String, Object?> result = await ref
            .read(il2CppAnalyzerProvider)
            .disassemble(
              package: package,
              symbol: stringArg(arguments, 'symbol'),
              address: stringArg(arguments, 'address'),
              count: intArg(arguments, 'count', fallback: 60) ?? 60,
            );
        return jsonEncode(result);
      } catch (error) {
        return jsonEncode(<String, Object?>{'error': _describe(error)});
      }
    },
  ),
  ];
  if (hasSelectedTarget) return tools;
  return tools
      .where(
        (ChatToolDefinition tool) =>
            !_targetScopedIl2CppTools.contains(tool.name),
      )
      .toList(growable: false);
}

/// 参数里的 package 优先，其次页面选中的目标，最后是 analyzer 的上次会话。
Future<String> _resolvePackage(Ref ref, Map<String, dynamic> arguments) async {
  final String explicit = stringArg(arguments, 'package');
  if (explicit.isNotEmpty) return explicit;
  final String selected = await ref.read(il2CppTargetProvider.future);
  if (selected.isNotEmpty) return selected;
  final String? last = ref.read(il2CppAnalyzerProvider).lastPackage;
  if (last != null && last.isNotEmpty) return last;
  throw const Il2CppException(
    'noPackage',
    detail:
        'No app selected. Ask the user to pick one with the IL2CPP chip or '
        'give the package name; do not scan installed apps or dump on your '
        'own.',
  );
}

String _describe(Object error) {
  if (error is Il2CppException) {
    return error.detail == null ? error.code : '${error.code}: ${error.detail}';
  }
  return '$error';
}
