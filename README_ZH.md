<p align="center">
  <img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" width="120" height="120" alt="AISUPASS" />
</p>

<h1 align="center">AISUPASS</h1>

<p align="center">
  <b>AI 提权助手</b><br />
  对话式提权工具，支持多种方式提权
</p>

<p align="center">
  <a href="README.md">English</a> · <b>简体中文</b>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg" alt="License: GPL-3.0" /></a>
  <img src="https://img.shields.io/badge/Android-11%2B-3DDC84.svg?logo=android&logoColor=white" alt="Android 11+" />
  <img src="https://img.shields.io/badge/Flutter-stable-02569B.svg?logo=flutter&logoColor=white" alt="Flutter" />
</p>

---

<table align="center">
  <tr>
    <th align="center" width="50%">官网</th>
    <th align="center" width="50%">发布</th>
  </tr>
  <tr>
    <td align="center"><a href="https://aisupass.org"><b>aisupass.org</b></a></td>
    <td align="center"><a href="https://github.com/dugongzi/Aisupass/releases"><b>GitHub Releases</b></a></td>
  </tr>
</table>

## 功能

| 模块 | 说明 |
| --- | --- |
| 设备洞察 | 设备信息、ROOT / ADB 状态、系统指标 |
| 提权 | GhostLock（CVE-2026-43499）、DirtyFrag（CVE-2026-43284）、GhostKey（CVE-2026-98260） |
| 内核表 | 从 `boot.img` 或 OTA 包导入，查看与编辑 |
| 排障 | 逐次运行记录与失败诊断 |
| GitHub | 在设置页绑定 personal access token，浏览、创建、编辑与删除仓库，阅读代码、在应用内提交文件修改，并让对话里的 AI 直接读写输入栏选中的仓库、创建分支与 PR |
| IL2CPP Dumper | 选择已安装的 Unity IL2CPP 应用，在设备上解包 `libil2cpp.so` 与 `global-metadata.dat`，dump 类型/方法/字段、搜索字符串并反汇编 ARM64；对话里也有对应工具 |
| APK 检查 | `apk_inspect` 分类应用（Unity、Flutter、React Native、Cordova、原生、Java 或已知加固），列出 dex/ABI/native 库/签名文件；`apk_extract`、`apk_copy` 把所需文件放到设备路径供二进制工具使用 |

## 上游代码怎么用

| 交付层 | 上游 | 固定版本 | 许可证 | 分发形态 |
| --- | --- | :---: | :---: | --- |
| shell（adb，uid 2000） | [libadb-android](https://github.com/MuntashirAkon/libadb-android)、[sun-security-android](https://github.com/MuntashirAkon/sun-security-android)、[conscrypt](https://github.com/google/conscrypt) | `3.1.1` / `1.1` / `2.5.3` | 双许可 / GPL-2.0+CE / Apache-2.0 | JitPack 与 Maven AAR |
| OTA 解包 | [commons-compress](https://github.com/apache/commons-compress)、[xz](https://github.com/tukaani-project/xz) | `1.27.1` / `1.10` | Apache-2.0 / 0BSD | Maven AAR |
| GhostLock | [YuKongA/ghostlock-app](https://github.com/YuKongA/ghostlock-app) | `4ebc726` | Apache-2.0 | [jni/cve43499](android/app/src/main/jni/cve43499) → `libghostlock.so` |
| DirtyFrag | [DONGDERS/DirtyFalg-vr](https://github.com/DONGDERS/DirtyFalg-vr)、[payload_extract_rs](https://github.com/YuKongA/payload_extract_rs) | `d4f5c9f` / `5534f07` | GPL-2.0-only / GPL-2.0 | [jni/dfroot](android/app/src/main/jni/dfroot)、[jni/vrext](android/app/src/main/jni/vrext) |
| GhostKey | [Again1996-bit/CVE-2026-98260-GhostKey](https://github.com/Again1996-bit/CVE-2026-98260-GhostKey) | `9c216a8` | **无** | [jni/cve98260](android/app/src/main/jni/cve98260) → `libcve98260.so` |
| 预编译载荷 | [hmascs/KSuRoot](https://github.com/hmascs/KSuRoot) | `4.1.2` | Apache-2.0 | [jniLibs/arm64-v8a](android/app/src/main/jniLibs/arm64-v8a)，129 个 `.so` 中的 127 个 |

> 逐组件出处、逐文件修改声明、72 个载荷上游的分布与未决许可证风险，见 **[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)**。root 管理器既不链接也不随包：应用只定位**选中的那个管理器自带**的 `ksud`（固定名优先，否则靠指纹 + 真跑一次 `late-load --help` 确认），在进程外调用。

## 构建

需要 Flutter、JDK 17、Android SDK（minSdk 30）与 Flutter 声明的 NDK 版本。

```powershell
flutter pub get
flutter gen-l10n
flutter build apk --debug
```

| 步骤 | 说明 |
| --- | --- |
| `flutter gen-l10n` | 重新生成 `lib/l10n/app_localizations*.dart`，改动任何 `.arb` 后都要执行 |
| 原生编译 | 三条提权链由 Gradle + CMake 依据 [jni/CMakeLists.txt](android/app/src/main/jni/CMakeLists.txt) 构建 |
| 预编译产物 | `libvrext.so` 与 `libaisup_probe.so` 随仓库提交；重建 `libvrext.so` 需在 [jni/vrext](android/app/src/main/jni/vrext) 内执行 `cargo build --release --features http`，交叉编译配置在该目录的 `.cargo/config.toml` |

## GitHub 集成

**设置 → GitHub** 绑定 personal access token，无需内置 OAuth 应用或 client secret：

- Classic token：勾选 `repo` scope；需要在应用内删除仓库时再勾选 `delete_repo`。
- Fine-grained token：为要管理的仓库授予 **Contents**（读写）、**Metadata**（读取）和 **Administration**（读写）。

绑定后可浏览自己创建或参与的仓库，支持搜索、可见性筛选与排序。进入仓库可切换分支、浏览目录与 README、查看最近提交、编辑或新建文件、删除文件，并为每次改动填写提交说明。二进制文件与超过 GitHub Contents API 上限（1 MB）的文件只读；提交时文件已被他人修改会返回冲突提示，不会覆盖新内容。

对话输入栏还有仓库 chip：选中后 AI 通过 `github_*` 工具直接操作该仓库——递归文件树、读取文件及其 blob sha、提交新版本（默认分支或临时评审分支）、创建分支、开 pull request。每次写入都是 GitHub 上的真实提交并返回链接，token 不会出现在工具结果里。

Token 保存在平台安全存储（Keystore / Keychain / DPAPI / libsecret），只会发送到 `api.github.com`。

## IL2CPP Dumper

**设置 → IL2CPP Dumper** 或对话工具都能在设备本机分析已安装的 Unity IL2CPP 应用：

- 应用列表来自 `pm list packages -3 -f`，探测时执行 `pm path` 并扫描所有 split APK；
- APK 通过 ZIP 中央目录按范围读取，不整包下载，也不要求应用目录可写；
- 解析 `global-metadata.dat`（Unity metadata 24–31）：头部布局通过校验表偏移、名称指针和方法/字段范围自动选择，而不是写死某个版本；随后输出类型、方法、字段、token、镜像与字符串字面量；
- 在内存里解析 `libil2cpp.so`，提供符号、虚拟地址映射与 ARM64 反汇编；
- 若元数据被加密或版本未知，会如实报告 magic/version，并退回可打印字符串与符号扫描，不编造 dump。

对话输入栏的 IL2CPP chip 会打开带图标与名称的应用选择器（来自 PackageManager），选中的应用会被记住。对话工具：`il2cpp_apps`、`il2cpp_probe`、`il2cpp_dump`、`il2cpp_search`、`il2cpp_metadata_strings`、`il2cpp_elf_symbols`、`il2cpp_disassemble`。只分析自己拥有或获准分析的应用。

## Android APK 检查与修改

对话内置一个「折腾 Android 应用」的技能，按需通过 `skill_read` 加载，平时不占 token。它按带门槛的流程执行：先把修改写成可验证的一句话，确认 root 与真实工具链，用证据定位代码所在层，记录基线，一次只改一个变量，最后验证安装到设备的构建而不是相信文件名；并附带症状索引（重签后签名不匹配、缺 split、改了没效果、完整性校验等）。

配套工具：`apk_inspect`、`apk_extract`、`apk_copy`；静态/终端工作复用 `artifact_*`、`il2cpp_*`、`device_tool*`、`ai_shell`，运行时 hook 用应用内 Frida 页面。重打包与签名仍走 Termux（`apktool`、`zipalign`、`apksigner`），APK 不离开设备。流程结构参考 [h1neolzr7f/apk-reverse](https://github.com/h1neolzr7f/apk-reverse)（MIT）与 [Rudra-ravi/frida-skills](https://github.com/Rudra-ravi/frida-skills)，仅改写思路，未复制脚本。

## Token 效率

聊天从三个方面降低 token 与请求消耗：

- 内置技能只下发索引（id、名称、一句触发说明），正文通过 `skill_read(id)` 按需加载，约 10 KB 的说明不再随每次请求和每次工具续跑重复付费；
- 用户导入的技能与文档仍完整注入，整体仍受技能总开关控制；
- 工具结果上限 16 000 字符并附带截断说明，内置工具默认收窄（IL2CPP dump 150 类型/30 方法、GitHub 树 400 路径、读文件 16 000 字符），而不是整表 dump；
- 系统提示词加入简短的效率约定：复用已有证据、批量调用、不重复同参数调用、结果被截断就收窄查询、答案足够即停止。

索引/按需加载参考 [anthropics/skills](https://github.com/anthropics/skills) 的 Agent Skills 思路；工具纪律改写自 [undefdev/token-efficiency](https://github.com/undefdev/token-efficiency)（MIT）与 [valorisa/Claude-Skills](https://github.com/valorisa/Claude-Skills) 的说明（仅思路，未复制代码）。

## 许可证

本项目按 **GNU GPL v3.0** 分发（[LICENSE](LICENSE)）。

| 文件 | 用途 |
| --- | --- |
| [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) | 组件清单、修改声明、风险 |
| [LICENSES/Apache-2.0.txt](LICENSES/Apache-2.0.txt) | ghostlock-app、KSuRoot 及 Apache 系工件的全文 |
| [LICENSES/GPL-2.0.txt](LICENSES/GPL-2.0.txt) | DirtyFalg-vr 与 payload_extract_rs 的全文 |

`jni/cve43499`、`jni/dfroot`、`jni/vrext`、`jni/cve98260`、`jniLibs/arm64-v8a` 下各有一份 `NOTICE`，记录该目录的出处与改动。App 内「设置 → 关于 → 开源协议 / 第三方开源声明」可离线查看全部文档。

> **待处理**：GPL-2.0-only 与 GPL-3.0 的组合、GhostKey 移植缺少许可证——详见声明文件第 11 节。

## 致谢

- DirtyFrag 链路：[mitschud/DirtyFrag](https://github.com/mitschud/DirtyFrag)、[diabl0w/DFRoot](https://github.com/diabl0w/DFRoot)、[lsposed/lspromise](https://github.com/lsposed/lspromise)、[polygraphene/DFReroot](https://github.com/polygraphene/DFReroot)、[combeng6th/DirtyInit](https://github.com/combeng6th/DirtyInit)。
- KSuRoot 基于 [BuSung-dev/Root-My-Galaxy](https://github.com/BuSung-dev/Root-My-Galaxy)；其基线载荷配方源自 [boxiaolanya2008/CVE-2026-43499-Neo11Plus](https://github.com/boxiaolanya2008/CVE-2026-43499-Neo11Plus)。
