import 'dart:convert';

import 'package:Aisupass/features/susfs/domain/models/susfs_status.dart';
import 'package:Aisupass/features/susfs/presentation/providers/susfs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/presentation/widgets/chat/tools/tool_schema.dart';

/// SusFS 只读工具。
///
/// 只给状态，不给改：改 susfs 会直接影响系统对新进程的可见性，交给用户在
/// SusFS 页面上按按钮，别让模型代劳。
List<ChatToolDefinition> susfsTools(Ref ref) => <ChatToolDefinition>[
  ChatToolDefinition(
    name: 'susfs_status',
    description:
        'Read SUSFS state on this device: whether the kernel has susfs, the '
        'ksu_susfs binary path and version, the raw `ksu_susfs show` output '
        'and which subcommands this build supports. Use it before answering '
        'anything about susfs; never guess kernel support.',
    parameters: noArgsSchema,
    execute: (Map<String, dynamic> arguments) async {
      final SusfsStatus status = await ref.read(susfsProbeProvider.future);
      return jsonEncode(<String, Object?>{
        'available': status.available,
        'enabled': status.enabled,
        'binaryPath': status.binaryPath,
        'kernelVersion': status.kernelVersion,
        'toolVersion': status.moduleVersion,
        'supportedCommands': status.commands.toList()..sort(),
        'probeError': status.probeError,
        'rawShow': status.rawShow,
      });
    },
  ),
];
