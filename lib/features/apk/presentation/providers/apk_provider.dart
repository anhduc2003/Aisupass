import 'package:Aisupass/core/providers/channel_exec_provider.dart';
import 'package:Aisupass/features/apk/data/apk_inspector.dart';
import 'package:Aisupass/features/binary/data/datasources/device_file_datasource.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 通用 APK 检查入口：跟随当前命令通道。
final Provider<ApkInspector> apkInspectorProvider = Provider<ApkInspector>(
  (Ref ref) => ApkInspector(
    files: DeviceFileDatasource(exec: ref.watch(channelShellExecProvider)),
    exec: ref.watch(channelShellExecProvider),
  ),
);
