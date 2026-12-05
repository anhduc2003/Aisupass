import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:Aisupass/features/binary/data/artifact_analyzer.dart';
import 'package:Aisupass/features/binary/domain/models/artifact_codecs.dart';
import 'package:Aisupass/features/binary/presentation/providers/artifact_provider.dart';
import 'package:Aisupass/features/chat/domain/models/chat_tool.dart';
import 'package:Aisupass/features/chat/presentation/widgets/chat/tools/tool_schema.dart';

/// 设备文件分析工具：把 .so / .lua / 资源文件的「看、查、改、解」拆成小步。
///
/// 设计目标是让模型少走弯路：每一步都返回结构化事实 + 下一步建议，
/// 并且只取需要的那一段字节，不把几十 MB 的库整个搬进上下文。
List<ChatToolDefinition> artifactTools(Ref ref) => <ChatToolDefinition>[
  ChatToolDefinition(
    name: 'artifact_probe',
    description:
        'Inspect one file on the device as root: size, magic, entropy, ELF '
        'header (class/machine/type) or Lua version, plus the first 64 bytes. '
        'Call this first for any .so/.lua/binary question instead of guessing '
        'from the file name. Returns `next` steps tailored to what it found.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(
          description:
              'Absolute device path, e.g. '
              '/data/app/~~x/base.apk or /data/local/tmp/libgame.so',
        ),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(await analyzer.probe(requireString(arguments, 'path')));
    },
  ),
  ChatToolDefinition(
    name: 'device_dir_list',
    description:
        'List a directory on the device as root. Use it to confirm a file '
        'exists before probing it; do not guess paths.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute directory path.'),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      final String path = requireString(arguments, 'path');
      try {
        return jsonEncode(<String, Object?>{
          'path': path,
          'listing': await analyzer.files.listDir(path),
        });
      } catch (error) {
        return jsonEncode(<String, Object?>{'path': path, 'error': '$error'});
      }
    },
  ),
  ChatToolDefinition(
    name: 'elf_sections',
    description:
        'List ELF sections of a .so with offset/size. Use the offsets with '
        'binary_hex_read; use .dynsym/.symtab presence to decide whether '
        'elf_symbols can find names.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the ELF file.'),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.sections(requireString(arguments, 'path')),
      );
    },
  ),
  ChatToolDefinition(
    name: 'elf_symbols',
    description:
        'Search exported/imported symbol names in a .so (case-insensitive '
        'substring, e.g. "lua", "xxtea", "decrypt"). Returns addresses and '
        'sizes. This is how you find the routine instead of reading strings '
        'blindly; pair it with file_strings for the same keyword.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the ELF file.'),
        'filter': stringProperty(
          description:
              'Case-insensitive substring; empty lists the first ones.',
        ),
        'limit': intProperty(
          description: 'Maximum symbols to return. Defaults to 200.',
          minimum: 1,
          maximum: 1000,
        ),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.symbols(
          requireString(arguments, 'path'),
          filter: stringArg(arguments, 'filter'),
          limit: intArg(arguments, 'limit', fallback: 200) ?? 200,
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'elf_string_xrefs',
    description:
        'Find the code that loads a given string inside a stripped AArch64 '
        'library: scans .text for ADRP+ADD pairs pointing at the string, then '
        'reports the code address and the nearest function start (file offset '
        'included). This is how you go from a UI label to the routine behind '
        'it before patching. If it returns no xrefs, say so and fall back to '
        'arm64_functions.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the ELF file.'),
        'needle': stringProperty(
          description: 'Exact text fragment to locate, e.g. a menu label.',
        ),
        'limit': intProperty(
          description: 'Maximum xrefs. Defaults to 20.',
          minimum: 1,
          maximum: 100,
        ),
      },
      required: <String>['path', 'needle'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.stringXrefs(
          requireString(arguments, 'path'),
          needle: requireString(arguments, 'needle'),
          limit: intArg(arguments, 'limit', fallback: 20) ?? 20,
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'arm64_functions',
    description:
        'Heuristics for stripped AArch64 libraries: function starts detected '
        'by common prologues, plus the most-called BL targets. Use it when '
        'symbols and string xrefs give nothing; patch only after reading the '
        'exact instructions with binary_hex_read.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the ELF file.'),
        'limit': intProperty(
          description: 'How many entries per list. Defaults to 40.',
          minimum: 1,
          maximum: 200,
        ),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.arm64Functions(
          requireString(arguments, 'path'),
          limit: intArg(arguments, 'limit', fallback: 40) ?? 40,
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'ai_shell',
    description:
        'The AI terminal: a persistent root shell on the device whose cd/env/'
        'variables survive between calls. action=start boots it; action=run '
        'appends a command and returns the newest output plus whether the done '
        'marker appeared; action=read returns output from an offset (page long '
        'results); action=stop cleans up. Prefer this over many one-shot shell '
        'calls when a task needs several steps in the same directory.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'action': stringProperty(
          description: 'start, run, read or stop.',
          allowedValues: <String>['start', 'run', 'read', 'stop'],
        ),
        'command': stringProperty(description: 'Command for action=run.'),
        'offset': intProperty(
          description: 'Byte offset for action=read (from nextOffset).',
        ),
        'waitMs': intProperty(
          description: 'How long to wait after sending. Defaults to 1500.',
          minimum: 200,
          maximum: 10000,
        ),
      },
      required: <String>['action'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      final String action = requireString(arguments, 'action');
      switch (action) {
        case 'start':
          return jsonEncode(await analyzer.aiShellStart());
        case 'run':
          return jsonEncode(
            await analyzer.aiShellRun(
              requireString(arguments, 'command'),
              waitMs: intArg(arguments, 'waitMs', fallback: 1500) ?? 1500,
            ),
          );
        case 'read':
          return jsonEncode(
            await analyzer.aiShellRead(
              intArg(arguments, 'offset', fallback: 0) ?? 0,
            ),
          );
        case 'stop':
          return jsonEncode(await analyzer.aiShellStop());
        default:
          return jsonEncode(<String, Object?>{'error': 'unknown action'});
      }
    },
  ),
  ChatToolDefinition(
    name: 'toolchain_ensure',
    description:
        'Check a list of tools and, when the user agreed, install the missing '
        'ones through Termux\'s official package manager (signed packages). '
        'Reports before/after availability. Never downloads arbitrary binaries; '
        'when Termux is missing it says so and asks the user once to install '
        'Termux from F-Droid.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'tools': stringListProperty(
          description: 'Tool names, e.g. ["radare2", "lsof"].',
          minItems: 1,
          maxItems: 20,
        ),
        'install': boolProperty(
          description:
              'Install missing tools through Termux. Defaults to false.',
        ),
      },
      required: <String>['tools'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      final List<String> tools =
          (arguments['tools'] as List<Object?>? ?? const <Object?>[])
              .map((Object? item) => '$item')
              .toList(growable: false);
      return jsonEncode(
        await analyzer.toolchainEnsure(
          tools,
          install: boolArg(arguments, 'install', fallback: false),
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'toolchain_status',
    description:
        'Detailed Java/C++/Rust toolchain status: java, javac, gradle, clang++, '
        'g++, cmake, make, rustc, cargo — path, version and the Termux package '
        'that provides it. Call it before promising a build; the app does not '
        'bundle these compilers.',
    parameters: noArgsSchema,
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(await analyzer.languageToolchains());
    },
  ),
  ChatToolDefinition(
    name: 'project_build',
    description:
        'Detect a project in a directory (Cargo.toml, gradle files, '
        'CMakeLists.txt, Makefile) and report the build command plus missing '
        'toolchain. With run=true it actually builds through the root shell and '
        'returns the tail of the output. Never claim success without exitCode 0.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute project directory.'),
        'run': boolProperty(
          description: 'Actually build. Defaults to false (dry plan).',
        ),
        'timeoutMs': intProperty(
          description: 'Build timeout. Defaults to 600000.',
          minimum: 10000,
          maximum: 3600000,
        ),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.projectBuild(
          requireString(arguments, 'path'),
          run: boolArg(arguments, 'run', fallback: false),
          timeoutMs: intArg(arguments, 'timeoutMs', fallback: 600000) ?? 600000,
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'device_toolchains',
    description:
        'List which analysis tools exist on the device right now (radare2, '
        'gdb, lldb, clang, nasm, nm, objdump, readelf, hexdump, apktool, '
        'baksmali, luac, unluac, nsenter, lsof, mountpoint, busybox, python). '
        'The app itself ships the artifact_*/elf_*/arm64_* tools; the rest is '
        'used only when the device has them. Call this before planning work '
        'that needs an external tool.',
    parameters: noArgsSchema,
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(await analyzer.toolchains());
    },
  ),
  ChatToolDefinition(
    name: 'device_tool_run',
    description:
        'Run one whitelisted external tool on the device (only when present): '
        'radare2, gdb, lldb, clang, gcc, nasm, nm, objdump, readelf, hexdump, '
        'apktool, baksmali, smali, luac, unluac, nsenter, lsof, mountpoint, '
        'busybox. Arguments are passed as an array (no shell quoting needed). '
        'If the tool is missing the result says so; then use built-in tools.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'tool': stringProperty(
          description: 'Tool name from device_toolchains, e.g. "radare2".',
        ),
        'args': stringListProperty(
          description: 'Arguments passed verbatim to the tool.',
          maxItems: 64,
        ),
        'timeoutMs': intProperty(
          description: 'Timeout in milliseconds. Defaults to 120000.',
          minimum: 1000,
          maximum: 600000,
        ),
      },
      required: <String>['tool'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      final List<String> args =
          (arguments['args'] as List<Object?>? ?? const <Object?>[])
              .map((Object? item) => '$item')
              .toList(growable: false);
      return jsonEncode(
        await analyzer.runTool(
          requireString(arguments, 'tool'),
          args,
          timeoutMs: intArg(arguments, 'timeoutMs', fallback: 120000) ?? 120000,
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'device_lsof',
    description:
        'List processes that currently hold a given file open (scans /proc, no '
        'lsof binary needed). Useful to prove whether a running app has the '
        'library/script you are about to patch already mapped.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute file path.'),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.openBy(requireString(arguments, 'path')),
      );
    },
  ),
  ChatToolDefinition(
    name: 'device_mounts',
    description:
        'Show mounts related to a path and whether it is a mount point, from '
        '/proc/self/mounts (no mountpoint binary needed). Answers questions '
        'about /data/adb, tmpfs, noexec and overlay layouts.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path to inspect.'),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.mounts(requireString(arguments, 'path')),
      );
    },
  ),
  ChatToolDefinition(
    name: 'arm64_assemble',
    description:
        'Assemble a few AArch64 instructions into the exact bytes for '
        'binary_patch (nop, ret, br, blr, b, bl, movz, movn, movk, add, sub, '
        'cmp, ldr, str). Pass the code address when using b/bl. Unknown '
        'instructions return an error per line instead of guessed bytes.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'address': intProperty(
          description: 'Virtual address of the first instruction (for b/bl).',
        ),
        'lines': stringListProperty(
          description: 'One instruction per entry, e.g. "nop".',
          minItems: 1,
          maxItems: 64,
        ),
      },
      required: <String>['address', 'lines'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      final List<String> lines =
          (arguments['lines'] as List<Object?>? ?? const <Object?>[])
              .map((Object? item) => '$item')
              .toList(growable: false);
      return jsonEncode(
        analyzer.assemble(
          intArg(arguments, 'address', fallback: 0) ?? 0,
          lines,
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'arm64_disassemble',
    description:
        'Disassemble up to 2000 AArch64 instructions at a file offset (address '
        'is mapped through PT_LOAD). Use it to confirm exactly which '
        'instruction you are about to patch. Lines printed as `.word 0x…` are '
        'outside the decoder subset — read raw bytes before touching them.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the ELF file.'),
        'offset': intProperty(
          description: 'File offset to start at (from elf_sections/xrefs).',
        ),
        'count': intProperty(
          description: 'Instructions to decode. Defaults to 60.',
          minimum: 1,
          maximum: 2000,
        ),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.disassemble(
          requireString(arguments, 'path'),
          offset: intArg(arguments, 'offset', fallback: 0) ?? 0,
          count: intArg(arguments, 'count', fallback: 60) ?? 60,
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'elf_relocations',
    description:
        'Summarise RELA relocations and list dynamic imports (JUMP_SLOT / '
        'GLOB_DAT). Imports show which runtime APIs a stripped library uses '
        '(ptrace, fork, open, stat…), which explains detection behaviour '
        'without symbols.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the ELF file.'),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.relocations(requireString(arguments, 'path')),
      );
    },
  ),
  ChatToolDefinition(
    name: 'device_python',
    description:
        'Run a Python 3 script on the device, only if python3/python is '
        'installed there (Termux). The app does not bundle Python: when it is '
        'missing the result says so — then use the built-in artifact tools '
        'instead of asking the user to install anything.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'code': stringProperty(
          description: 'Python source to run; stdin is the script.',
        ),
        'timeoutMs': intProperty(
          description: 'Timeout in milliseconds. Defaults to 300000.',
          minimum: 1000,
          maximum: 600000,
        ),
      },
      required: <String>['code'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.files.runPython(
          requireString(arguments, 'code'),
          timeoutMs: intArg(arguments, 'timeoutMs', fallback: 300000) ?? 300000,
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'file_strings',
    description:
        'Scan printable strings inside a device file as root (tr|grep on the '
        'phone, so multi-MB libraries are fine). Use it to find keys, URLs, '
        'error messages and the anti-cheat keywords the app reacts to. '
        'Pattern is a case-insensitive extended regex, e.g. "xxtea|decrypt".',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the file.'),
        'pattern': stringProperty(
          description: 'Extended regex; empty means any string.',
        ),
        'minLength': intProperty(
          description: 'Minimum string length. Defaults to 6.',
          minimum: 1,
          maximum: 64,
        ),
        'limit': intProperty(
          description: 'Maximum matches. Defaults to 200.',
          minimum: 1,
          maximum: 500,
        ),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.strings(
          requireString(arguments, 'path'),
          pattern: stringArg(arguments, 'pattern'),
          minLength: intArg(arguments, 'minLength', fallback: 6) ?? 6,
          limit: intArg(arguments, 'limit', fallback: 200) ?? 200,
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'binary_hex_read',
    description:
        'Read raw bytes from a device file at an offset and show hex + ASCII. '
        'Use it to look at headers, section contents or verify a patch.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the file.'),
        'offset': intProperty(description: 'Byte offset. Defaults to 0.'),
        'length': intProperty(
          description: 'Bytes to read. Defaults to 256, max 65536.',
          minimum: 1,
          maximum: 65536,
        ),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.hexRead(
          requireString(arguments, 'path'),
          offset: intArg(arguments, 'offset', fallback: 0) ?? 0,
          length: intArg(arguments, 'length', fallback: 256) ?? 256,
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'binary_patch',
    description:
        'Overwrite bytes at a file offset (with a .aisupass.bak backup) and '
        'verify by reading back. This is a real write on the device: only do '
        'it when the user asked to modify the file, and report the offset and '
        'the backup path afterwards.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the file.'),
        'offset': intProperty(description: 'Byte offset to write at.'),
        'bytes': stringProperty(
          description: 'Hex bytes, e.g. "90 90" or "1f8b08".',
        ),
        'backup': boolProperty(
          description: 'Keep a .aisupass.bak copy first. Defaults to true.',
        ),
      },
      required: <String>['path', 'offset', 'bytes'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.patch(
          requireString(arguments, 'path'),
          offset: intArg(arguments, 'offset', fallback: 0) ?? 0,
          bytes: requireString(arguments, 'bytes'),
          backup: boolArg(arguments, 'backup', fallback: true),
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'artifact_decode',
    description:
        'Decode a compressed/encrypted artifact and write the result next to '
        'it. scheme=auto tries zlib, gzip, base64, xxtea (key "2dxLua" by '
        'default) and single-byte xor. Pass key as text or hex for xxtea/AES; '
        'AES also takes iv. Returns the output path, magic and a text preview. '
        'If auto fails, find the real algorithm/key with file_strings on the '
        'app .so before trying again — do not loop over schemes.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the input file.'),
        'scheme': stringProperty(
          description: 'Decoding scheme.',
          allowedValues: artifactSchemes,
        ),
        'key': stringProperty(
          description:
              'Key as text or hex (0x…). Empty uses the scheme default.',
        ),
        'iv': stringProperty(description: 'AES IV as hex/text, 16 bytes.'),
        'outPath': stringProperty(
          description:
              'Where to write the decoded file. Defaults to '
              '<path>.aisupass.decoded',
        ),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.decode(
          requireString(arguments, 'path'),
          scheme: stringArg(arguments, 'scheme').isEmpty
              ? 'auto'
              : stringArg(arguments, 'scheme'),
          key: stringArg(arguments, 'key'),
          iv: stringArg(arguments, 'iv'),
          outPath: stringArg(arguments, 'outPath'),
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'text_read',
    description:
        'Read UTF-8 text (Lua source, config, scripts) from a device file, '
        'optionally starting at an offset. Use it after artifact_probe says '
        'the file is Lua source.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the file.'),
        'offset': intProperty(description: 'Byte offset. Defaults to 0.'),
        'maxBytes': intProperty(
          description: 'Bytes to read. Defaults to 65536.',
          minimum: 1,
          maximum: 1048576,
        ),
      },
      required: <String>['path'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.readText(
          requireString(arguments, 'path'),
          offset: intArg(arguments, 'offset', fallback: 0) ?? 0,
          maxBytes: intArg(arguments, 'maxBytes', fallback: 65536) ?? 65536,
        ),
      );
    },
  ),
  ChatToolDefinition(
    name: 'text_write',
    description:
        'Replace a text file on the device with new content, keeping a '
        '.aisupass.bak copy. Use only when the user asked to edit a .lua or '
        'config file; read it first with text_read so the edit is deliberate.',
    parameters: objectSchema(
      properties: <String, dynamic>{
        'path': stringProperty(description: 'Absolute path of the file.'),
        'content': stringProperty(
          description: 'Full new file content (UTF-8).',
        ),
        'backup': boolProperty(description: 'Keep a backup. Defaults to true.'),
      },
      required: <String>['path', 'content'],
    ),
    execute: (Map<String, dynamic> arguments) async {
      final ArtifactAnalyzer analyzer = ref.read(artifactAnalyzerProvider);
      return jsonEncode(
        await analyzer.writeText(
          requireString(arguments, 'path'),
          requireString(arguments, 'content'),
          backup: boolArg(arguments, 'backup', fallback: true),
        ),
      );
    },
  ),
];
