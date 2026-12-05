import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:Aisupass/core/providers/channel_exec_provider.dart';
import 'package:Aisupass/features/binary/data/artifact_analyzer.dart';
import 'package:Aisupass/features/binary/data/datasources/device_file_datasource.dart';

/// 文件分析入口：跟随当前命令通道（ADB / Stellar / 本地 su 兜底）。
final Provider<ArtifactAnalyzer> artifactAnalyzerProvider =
    Provider<ArtifactAnalyzer>(
      (Ref ref) => ArtifactAnalyzer(
        files: DeviceFileDatasource(exec: ref.watch(channelShellExecProvider)),
      ),
    );
