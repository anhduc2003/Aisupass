import 'dart:math' as math;

import 'package:Aisupass/core/network/dio_client.dart';
import 'package:Aisupass/core/utils/su_shell.dart';
import 'package:Aisupass/features/frida/domain/models/frida_install.dart';
import 'package:Aisupass/generated/adb_shell.g.dart' as pigeon;
import 'package:archive/archive.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// 安装失败的原因：[code] 给界面选文案，[detail] 是设备或网络的原文。
class FridaInstallException implements Exception {
  const FridaInstallException(this.code, {this.detail});

  final String code;
  final String? detail;

  @override
  String toString() =>
      detail == null || detail!.isEmpty ? code : '$code: $detail';
}

/// 从官方 Frida release 安装 frida-server 与 frida-inject 到设备。
///
/// 下载在应用内完成、解压在应用内完成，只有最终的二进制经 stdin 写进
/// `/data/local/tmp`：这样不依赖设备上是否有 curl/xz/busybox，也不让
/// 来路不明的第三方脚本以 root 跑起来。来源固定是
/// `github.com/frida/frida/releases`，装前在界面上说明。
class FridaInstallDatasource {
  FridaInstallDatasource({
    required this._exec,
    required this._execWithStdin,
    Dio? dio,
  }) : _dio =
           dio ??
           createAppDio(
             receiveTimeout: const Duration(minutes: 10),
             sendTimeout: const Duration(minutes: 2),
             connectTimeout: const Duration(seconds: 20),
           );

  static const String deviceDir = '/data/local/tmp';
  static const String serverDevicePath = '$deviceDir/frida-server';
  static const String injectDevicePath = '$deviceDir/frida-inject';

  /// 单次推送超时：几十 MB 的二进制要过命令通道，比普通命令放得宽。
  static const int pushTimeoutMs = 300000;

  /// 每次写进设备的块大小：一次塞整份二进制会让通道两边各留一份几十 MB 的
  /// 副本，块小一点更稳，也便于失败后重来。
  static const int pushChunkBytes = 8 * 1024 * 1024;

  /// 解压上限：防止异常文件把内存吃光。
  static const int maxDecompressedBytes = 256 * 1024 * 1024;

  final ShellExec _exec;
  final ShellExecWithStdin _execWithStdin;
  final Dio _dio;

  /// 读设备 ABI；`getprop` 读不到时退回 `uname -m`。
  ///
  /// 命令通道本身没连上时直接报 `channelUnavailable`：这时候说「认不出架构」
  /// 是在甩锅给设备，实际是应用连不上它。
  Future<String> detectArch() async {
    final String abi = await _output('getprop ro.product.cpu.abi 2>/dev/null');
    final String? fromAbi = fridaArchForAbi(abi);
    if (fromAbi != null) return fromAbi;

    final String machine = await _output('uname -m 2>/dev/null');
    final String? fromUname = fridaArchForUname(machine);
    if (fromUname != null) return fromUname;

    throw FridaInstallException(
      'unknownArch',
      detail: <String>[
        abi,
        machine,
      ].where((String s) => s.isNotEmpty).join(' / '),
    );
  }

  /// 取最新版本号；API 不通就用固定版本，不让限流挡住安装。
  Future<String> resolveVersion() async {
    try {
      final Response<dynamic> response = await _dio.getUri<dynamic>(
        Uri.parse(fridaReleasesApiUrl),
        options: Options(
          responseType: ResponseType.json,
          headers: <String, String>{'User-Agent': 'Aisupass-Android'},
          receiveTimeout: const Duration(seconds: 20),
        ),
      );
      final String? tag = parseFridaReleaseTag(response.data);
      if (tag != null) return tag;
    } catch (_) {
      // 网络/限流/结构异常都退回固定版本：安装这件事不该被一个可选请求卡死。
    }
    return fridaPinnedVersion;
  }

  /// 完整安装流程：探测架构 → 定版本 → 逐个下载解压推送 → 校验可执行。
  Future<FridaInstallResult> install({
    void Function(FridaInstallEvent event)? onEvent,
  }) async {
    void emit(FridaInstallStage stage, {String asset = '', int percent = -1}) =>
        onEvent?.call(FridaInstallEvent(stage, asset: asset, percent: percent));

    emit(FridaInstallStage.detect);
    final String arch = await detectArch();

    emit(FridaInstallStage.resolve);
    final String version = await resolveVersion();

    final Map<FridaBinary, String> paths = <FridaBinary, String>{
      FridaBinary.server: serverDevicePath,
      FridaBinary.inject: injectDevicePath,
    };

    for (final FridaBinary binary in FridaBinary.values) {
      final String asset = fridaAssetName(
        version: version,
        arch: arch,
        binary: binary,
      );
      emit(FridaInstallStage.download, asset: asset, percent: 0);
      final Uint8List compressed = await _download(
        fridaDownloadUrl(version: version, arch: arch, binary: binary),
        onProgress: (int percent) =>
            emit(FridaInstallStage.download, asset: asset, percent: percent),
      );

      emit(FridaInstallStage.decompress, asset: asset);
      final Uint8List binaryBytes = await _decompress(compressed);

      emit(FridaInstallStage.push, asset: asset);
      await _push(paths[binary]!, binaryBytes);
    }

    emit(FridaInstallStage.done);
    return FridaInstallResult(
      version: version,
      arch: arch,
      serverPath: serverDevicePath,
      injectPath: injectDevicePath,
    );
  }

  Future<Uint8List> _download(
    String url, {
    required void Function(int percent) onProgress,
  }) async {
    try {
      final Response<dynamic> response = await _dio.getUri<dynamic>(
        Uri.parse(url),
        options: Options(
          responseType: ResponseType.bytes,
          headers: <String, String>{'User-Agent': 'Aisupass-Android'},
          receiveTimeout: const Duration(minutes: 10),
          followRedirects: true,
        ),
        onReceiveProgress: (int received, int total) {
          if (total > 0) onProgress((received * 100 / total).floor());
        },
      );
      final Object? data = response.data;
      if (data is! Uint8List) {
        throw const FridaInstallException('downloadFailed');
      }
      if (data.isEmpty) throw const FridaInstallException('downloadFailed');
      return data;
    } on FridaInstallException {
      rethrow;
    } catch (error) {
      throw FridaInstallException('downloadFailed', detail: '$error');
    }
  }

  /// 解压放到后台 isolate：几十 MB 的 xz 在主线程解会让界面卡住好几秒。
  Future<Uint8List> _decompress(Uint8List compressed) async {
    final Uint8List raw;
    try {
      raw = await compute(_decodeXzBytes, compressed);
    } catch (error) {
      throw FridaInstallException('decompressFailed', detail: '$error');
    }
    if (!looksLikeElf(raw)) throw const FridaInstallException('notElf');
    return raw;
  }

  /// 二进制分块经 stdin 原样写入，不 base64 绕行。
  ///
  /// 写完核对设备上的字节数：通道中途断掉也只会留下一个体积不符的文件，
  /// 在这里就被挡下，而不是等到运行时报一句看不懂的错。
  Future<void> _push(String path, Uint8List bytes) async {
    // 先删旧文件：写失败时不会留下一半新的、一半旧的可执行文件。
    await _exec('rm -f "$path"', 15000);
    int offset = 0;
    while (offset < bytes.length) {
      final int end = math.min(offset + pushChunkBytes, bytes.length);
      final pigeon.ShellExecResult written = await _execWithStdin(
        offset == 0 ? 'cat > "$path"' : 'cat >> "$path"',
        pushTimeoutMs,
        Uint8List.sublistView(bytes, offset, end),
      );
      if (written.timedOut) throw const FridaInstallException('pushTimeout');
      if (written.exitCode != 0) {
        throw FridaInstallException('pushFailed', detail: _detailOf(written));
      }
      offset = end;
    }

    final String size = await _output('stat -c %s "$path" 2>/dev/null');
    if (size.isNotEmpty && size != '${bytes.length}') {
      throw FridaInstallException(
        'pushFailed',
        detail: 'size ${size.trim()} != ${bytes.length}',
      );
    }

    final pigeon.ShellExecResult chmod = await _exec(
      'chmod 755 "$path"',
      15000,
    );
    if (chmod.exitCode != 0) {
      throw FridaInstallException('pushFailed', detail: _detailOf(chmod));
    }
  }

  /// 跑一条只读命令并取 stdout；通道没起来就抛 `channelUnavailable`。
  Future<String> _output(String command) async {
    final pigeon.ShellExecResult result = await _exec(command, 15000);
    if (result.exitCode == -1) {
      throw FridaInstallException(
        'channelUnavailable',
        detail: result.stderr.trim(),
      );
    }
    return result.stdout.trim();
  }

  static String _detailOf(pigeon.ShellExecResult result) {
    final String stderr = result.stderr.trim();
    if (stderr.isNotEmpty) return stderr;
    final String stdout = result.stdout.trim();
    if (stdout.isNotEmpty) return stdout;
    return 'exit ${result.exitCode}';
  }
}

/// 后台 isolate 里的解压函数；`compute` 需要顶层函数。
Uint8List _decodeXzBytes(Uint8List compressed) => XZDecoder().decodeBytes(
  compressed,
  maxOutputSize: FridaInstallDatasource.maxDecompressedBytes,
);
