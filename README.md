<p align="center">
  <img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" width="120" height="120" alt="AISUPASS" />
</p>

<h1 align="center">AISUPASS</h1>

<p align="center">
  <b>AI escalation assistant</b><br />
  A conversational escalation tool with multiple escalation methods
</p>

<p align="center">
  <b>English</b> · <a href="README_ZH.md">简体中文</a>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-GPL--3.0-blue.svg" alt="License: GPL-3.0" /></a>
  <img src="https://img.shields.io/badge/Android-11%2B-3DDC84.svg?logo=android&logoColor=white" alt="Android 11+" />
  <img src="https://img.shields.io/badge/Flutter-stable-02569B.svg?logo=flutter&logoColor=white" alt="Flutter" />
</p>

---

<table align="center">
  <tr>
    <th align="center" width="50%">Website</th>
    <th align="center" width="50%">Releases</th>
  </tr>
  <tr>
    <td align="center"><a href="https://aisupass.org"><b>aisupass.org</b></a></td>
    <td align="center"><a href="https://github.com/dugongzi/Aisupass/releases"><b>GitHub Releases</b></a></td>
  </tr>
</table>

## Capabilities

| Module | What it does |
| --- | --- |
| Device insight | Device info, ROOT / ADB status, system metrics |
| Escalation | GhostLock (CVE-2026-43499), DirtyFrag (CVE-2026-43284), GhostKey (CVE-2026-98260) |
| Kernel profiles | Import from `boot.img` or OTA packages, then inspect and edit |
| Diagnostics | Per-run logs with failure diagnosis |
| GitHub | Link a personal access token from Settings, then browse, create, edit and delete repositories, read code, commit file changes, and let the chat AI read, edit and open pull requests on the repository picked in the composer |
| IL2CPP Dumper | Pick an installed Unity IL2CPP app and the app extracts `libil2cpp.so` plus `global-metadata.dat` on-device, dumps types/methods/fields, searches string literals and disassembles ARM64 code; also available as chat tools |
| APK inspection | `apk_inspect` classifies an installed app (Unity, Flutter, React Native, Cordova, native, Java, or a known packer), lists dex/ABI/native libs/signature files and matching entries; `apk_extract` and `apk_copy` put the needed files on a device path for the binary tools |

## How upstream code is used

| Layer | Upstream | Pinned | License | Shipped as |
| --- | --- | :---: | :---: | --- |
| Shell (adb, uid 2000) | [libadb-android](https://github.com/MuntashirAkon/libadb-android), [sun-security-android](https://github.com/MuntashirAkon/sun-security-android), [conscrypt](https://github.com/google/conscrypt) | `3.1.1` / `1.1` / `2.5.3` | dual / GPL-2.0+CE / Apache-2.0 | JitPack & Maven AARs |
| OTA unpack | [commons-compress](https://github.com/apache/commons-compress), [xz](https://github.com/tukaani-project/xz) | `1.27.1` / `1.10` | Apache-2.0 / 0BSD | Maven AARs |
| GhostLock | [YuKongA/ghostlock-app](https://github.com/YuKongA/ghostlock-app) | `4ebc726` | Apache-2.0 | [jni/cve43499](android/app/src/main/jni/cve43499) → `libghostlock.so` |
| DirtyFrag | [DONGDERS/DirtyFalg-vr](https://github.com/DONGDERS/DirtyFalg-vr), [payload_extract_rs](https://github.com/YuKongA/payload_extract_rs) | `d4f5c9f` / `5534f07` | GPL-2.0-only / GPL-2.0 | [jni/dfroot](android/app/src/main/jni/dfroot), [jni/vrext](android/app/src/main/jni/vrext) |
| GhostKey | [Again1996-bit/CVE-2026-98260-GhostKey](https://github.com/Again1996-bit/CVE-2026-98260-GhostKey) | `9c216a8` | **none** | [jni/cve98260](android/app/src/main/jni/cve98260) → `libcve98260.so` |
| Payloads | [hmascs/KSuRoot](https://github.com/hmascs/KSuRoot) | `4.1.2` | Apache-2.0 | [jniLibs/arm64-v8a](android/app/src/main/jniLibs/arm64-v8a), 127 of 129 `.so` |

> Per-component provenance, per-file modification statements, the 72-repo payload breakdown and open license risks live in **[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)** (Chinese). Root managers are neither linked nor bundled: the app locates the selected manager's own `ksud` (fixed name first, otherwise fingerprint + a real `late-load --help` probe) and invokes it out of process.

## Build

Requires Flutter, JDK 17, Android SDK (minSdk 30) and the NDK version declared by Flutter.

```powershell
flutter pub get
flutter gen-l10n
flutter build apk --debug
```

| Step | Notes |
| --- | --- |
| `flutter gen-l10n` | Regenerates `lib/l10n/app_localizations*.dart`; run it after editing any `.arb` |
| Native build | The three escalation chains are compiled by Gradle + CMake from [jni/CMakeLists.txt](android/app/src/main/jni/CMakeLists.txt) |
| Prebuilts | `libvrext.so` and `libaisup_probe.so` are committed; to rebuild `libvrext.so` run `cargo build --release --features http` inside [jni/vrext](android/app/src/main/jni/vrext), with cross-compile settings in that directory's `.cargo/config.toml` |

## GitHub integration

**Settings → GitHub** links a personal access token (no OAuth app or client secret is bundled):

- Classic token: select the `repo` scope, plus `delete_repo` if you want to delete repositories from the app.
- Fine-grained token: grant **Contents** (read and write), **Metadata** (read) and **Administration** (read and write) on the repositories you want to manage.

Once linked, the page lists repositories you own or collaborate on, with search, visibility filters and sorting. Inside a repository you can switch branches, browse directories and the README, read recent commits, edit or create files, delete files, and commit every change with its own message. Binary files and blobs above the GitHub Contents API limit (1 MB) open read-only. A stale edit comes back as a conflict and is reported instead of overwriting newer work.

The chat composer also has a repository chip. Once a repository is picked, the assistant works on it directly through the `github_*` tools: list the recursive file tree, read a file with its blob sha, commit a new version (default branch or a review branch created on the fly), create branches and open pull requests. Every write is a real GitHub commit and returns its URL, and the token never appears in tool output.

The token is kept in the platform secure storage (Keystore / Keychain / DPAPI / libsecret) and is only sent to `api.github.com`.

## IL2CPP Dumper

**Settings → IL2CPP Dumper**, or the chat tools, analyse an installed Unity IL2CPP app on the device itself:

- the app list comes from `pm list packages -3 -f`; probing runs `pm path` and scans every split APK;
- APKs are read through their ZIP central directory with ranged reads, so nothing is downloaded whole and no app directory needs to be writable;
- `global-metadata.dat` is parsed for Unity metadata versions 24–31: the header layout is selected by validating table offsets, name pointers and method/field ranges instead of hardcoding one version, then types, methods, fields, tokens, images and string literals are exposed;
- `libil2cpp.so` is parsed in memory for symbols, virtual-address mapping and ARM64 disassembly;
- if the metadata is encrypted or uses an unknown layout, the tool reports the magic/version and falls back to printable-string and symbol scans instead of inventing a dump.

In chat, the IL2CPP chip next to the repository chip opens an app picker with icons and display names (backed by PackageManager), and the chosen app is remembered for later messages. Tools: `il2cpp_apps`, `il2cpp_probe`, `il2cpp_dump`, `il2cpp_search`, `il2cpp_metadata_strings`, `il2cpp_elf_symbols` and `il2cpp_disassemble`. Only analyse apps you own or are allowed to inspect.

## Android APK inspection and patching

The chat has a built-in skill for tinkering with Android apps. It is loaded on demand (`skill_read`), so it costs nothing until an app-modding question comes up, and it follows a procedure with gates rather than loose advice: write the change as a testable sentence, check the real toolchain and root access, locate the owning layer from evidence, record a baseline, change one variable at a time, and verify the installed build instead of trusting a filename. It also carries a symptom index for the failures that look healthy (signature mismatch after repack, missing split, patch with no effect, integrity checks).

Supporting tools: `apk_inspect`, `apk_extract`, `apk_copy`; existing `artifact_*`, `il2cpp_*`, `device_tool*` and `ai_shell` tools cover the static and terminal work, and the Frida page covers runtime hooks. Repacking and signing stay in Termux (`apktool`, `zipalign`, `apksigner`) because the APK never leaves the device. The procedure structure is adapted (ideas only, no copied scripts) from [h1neolzr7f/apk-reverse](https://github.com/h1neolzr7f/apk-reverse) (MIT) and [Rudra-ravi/frida-skills](https://github.com/Rudra-ravi/frida-skills).

## Token efficiency

The chat is built to spend fewer tokens and requests on the same work:

- built-in skills are sent as a short index (id, name, one-line trigger); the full text is loaded on demand with `skill_read(id)`, so ~10 KB of guidance no longer rides on every request and every tool round;
- user-imported skills and documents are still injected in full, and the whole mechanism follows the user's skills toggle;
- tool results are capped (16 000 characters) with an explicit truncation note, and the built-in tools default to narrow slices (IL2CPP dumps 150 types / 30 methods, GitHub trees 400 paths, file reads 16 000 characters) instead of full dumps;
- the system prompt carries a short efficiency contract: reuse evidence, batch calls, never repeat an identical call, narrow a truncated query instead of retrying bigger, and stop once the answer is supported.

The index/lazy-loading design follows the Agent Skills idea from [anthropics/skills](https://github.com/anthropics/skills); the tool-discipline rules were adapted (ideas only, no copied code) from [undefdev/token-efficiency](https://github.com/undefdev/token-efficiency) (MIT) and [valorisa/Claude-Skills](https://github.com/valorisa/Claude-Skills).

## License

Distributed under **GNU GPL v3.0** ([LICENSE](LICENSE)).

| Artifact | Purpose |
| --- | --- |
| [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) | Component inventory, modification statements, risks |
| [LICENSES/Apache-2.0.txt](LICENSES/Apache-2.0.txt) | Apache-2.0 text for ghostlock-app, KSuRoot and Apache-licensed artifacts |
| [LICENSES/GPL-2.0.txt](LICENSES/GPL-2.0.txt) | GPL-2.0 text for DirtyFalg-vr and payload_extract_rs |

`NOTICE` files under `jni/cve43499`, `jni/dfroot`, `jni/vrext`, `jni/cve98260` and `jniLibs/arm64-v8a` record provenance per vendored directory. In the app, **Settings → About → License / Third-party Notices** renders all of these offline.

> **Open issues**: the GPL-2.0-only / GPL-3.0 combination and the unlicensed GhostKey port — see §11 of the notices file.

## Credits

- DirtyFrag chain: [mitschud/DirtyFrag](https://github.com/mitschud/DirtyFrag), [diabl0w/DFRoot](https://github.com/diabl0w/DFRoot), [lsposed/lspromise](https://github.com/lsposed/lspromise), [polygraphene/DFReroot](https://github.com/polygraphene/DFReroot), [combeng6th/DirtyInit](https://github.com/combeng6th/DirtyInit).
- KSuRoot is based on [BuSung-dev/Root-My-Galaxy](https://github.com/BuSung-dev/Root-My-Galaxy); its baseline payload recipes derive from [boxiaolanya2008/CVE-2026-43499-Neo11Plus](https://github.com/boxiaolanya2008/CVE-2026-43499-Neo11Plus).
