# VMware Workstation Simplified Chinese Edition

[简体中文](README.md) | **English** | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md)

[![Build](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/actions/workflows/build.yml/badge.svg)](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform: Windows](https://img.shields.io/badge/Platform-Windows%20x64-blue.svg)](#requirements)
[![Language: zh_CN](https://img.shields.io/badge/Language-Simplified%20Chinese-red.svg)](#download)

Restores the Simplified Chinese UI that VMware Workstation no longer ships: one installer, Chinese right after installation.

> [!IMPORTANT]
> This is an unofficial localization project, not affiliated with Broadcom or VMware. VMware and VMware Workstation are trademarks of VMware, a Broadcom company.

## Contents

- [Overview](#overview)
- [Download](#download)
- [Features](#features)
- [Requirements](#requirements)
- [Installation](#installation)
- [Uninstallation](#uninstallation)
- [How localization works](#how-localization-works)
- [Known limitations](#known-limitations)
- [Building from source](#building-from-source)
- [Adding a new version](#adding-a-new-version)
- [Repository layout](#repository-layout)
- [Acknowledgements](#acknowledgements)
- [Copyright](#copyright)

## Overview

Since 25H2, VMware Workstation ships only English, French, Japanese and Spanish UIs. This project packages the official installer together with Simplified Chinese resources into a single installer: it silently installs the official build, then deploys the Chinese language files, Chinese tray and default locale automatically.

Each version has its own release, and the asset keeps the official file name, so download URLs stay stable.

## Download

| Version | Product version | Build | Status | Download |
| --- | --- | --- | --- | --- |
| 26H2 | 26.5.0 | 25993741 | ✅ Available | [Chinese installer](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H2/VMware-Workstation-Full-26H2-25993741.exe) · [SHA256SUMS.txt](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/26H2/SHA256SUMS.txt) |
| 25H2 | — | — | 🚧 In preparation | — |
| 26H1 | — | — | 🚧 In preparation | — |
| 27H1 / 27H2 | — | — | 📋 Planned | — |

Notes:

- The per-version release (for example `26H2`) contains the **Chinese installer**; end users download from there.
- The [`official`](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/tag/official) release stores the **official installers** purely as build inputs.
- Verify the download against `SHA256SUMS.txt` in the same release before installing.

## Features

- **Chinese immediately**: main UI, menus, dialogs and tray in Simplified Chinese, no manual patching.
- **Unmodified official core**: embeds and silently installs the official build; no component removal, no `vmwarebase.dll` patching, no SLIC / MSDM / Mac unlock.
- **Fully restorable**: replaced files are backed up to `backup-zh_CN\<timestamp>\`; uninstalling restores the English originals first.
- **Strict version matching**: build-time size and SHA256 checks abort on any mismatch; resources are never reused across versions.
- **Silent install**: `VMware-Workstation-Full-<version>-<build>.exe /S`.

## Requirements

Same as the official build: 64-bit Windows 10 / 11 on a 64-bit x86 processor. Administrator rights are required.

## Installation

1. Close VMware Workstation and all virtual machines.
2. Run the downloaded installer and pick the install directory (default `C:\Program Files\VMware\VMware Workstation`).
3. The installer silently installs the official build (accepting the VMware EULA) and applies the localization; this takes a few minutes.
4. Open VMware from the desktop or Start menu shortcut; the UI is in Simplified Chinese. Reboot first if prompted.

## Uninstallation

Uninstall "VMware Workstation Pro \<version\> 简体中文版" from Windows Settings → Apps. It restores the English originals, removes the locale setting, then silently uninstalls VMware.

Do not uninstall the official "VMware Workstation" entry directly, or localization backups and settings will be left behind.

## How localization works

Following the full localization approach of [Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN):

| Step | What happens |
| --- | --- |
| Language files | `vmui-zh_CN.dll`, `vmappsdk-zh_CN.dll`, `vmware.vmsg` copied to `messages\zh_CN` |
| Tray | Replaced with the Chinese `vmware-tray.exe` (per-version option) |
| Default locale | `pref.locale = "zh_CN"` in the current user's `%APPDATA%\VMware\preferences.ini`, other lines preserved |
| Backup | Originals saved to `backup-zh_CN\<timestamp>\` with a manifest for uninstall |

## Known limitations

- **Unsigned installer**: modifying resources invalidates Broadcom's signature, and their private key is not available to restore it. If SmartScreen shows "unknown publisher", verify the hash against `SHA256SUMS.txt` first (`Get-FileHash .\VMware-Workstation-Full-26H2-25993741.exe -Algorithm SHA256` in PowerShell), then choose "More info → Run anyway". Never run a file whose hash does not match.
- With the `pref.locale` approach, a few components such as the Virtual Network Editor may remain in English; the main UI and tray are Chinese.
- The locale is written for the installing Windows user only; other users can add `pref.locale = "zh_CN"` to their own `preferences.ini`.
- Upgrading or reinstalling the official build overwrites the localization; rerun the matching Chinese installer afterwards.

## Building from source

Only code lives in this repository; all version data is centralized in [`versions.json`](versions.json):

```powershell
# Requires Windows + NSIS 3 (choco install nsis -y)
./build.ps1 -Version 26H2
# Output: dist/VMware-Workstation-Full-26H2-25993741.exe and dist/SHA256SUMS.txt
```

The `Build zh_CN installer` GitHub Actions workflow is manual-only with a version dropdown: it downloads and verifies inputs on a Windows runner, compiles, smoke-tests a silent install, and publishes to the release named after the version label, keeping the official file name.

## Adding a new version

Adding a version such as 27H1 only takes one new config entry:

1. Upload the 27H1 official installer to the [`official`](https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/tag/official) release.
2. Prepare zh_CN resources built for that exact build, pinned to a source repository commit and directory; never reuse the previous version's DLLs.
3. Add an entry to `versions.json` following the 26H2 format and set `ready` to `true`. The official URL pattern is fixed: `https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/releases/download/official/<official file name>`.
4. Add the label to the workflow version options and run it; the Chinese installer is published to the release with the same tag.

Incomplete entries (`ready: false` or missing fields) fail the build with a clear list of what is missing. 26H1 is currently in that state, waiting for its official installer.

## Repository layout

| Path | Purpose |
| --- | --- |
| `versions.json` | All version data: official package, resources, hashes, readiness |
| `build.ps1` | Downloads and verifies inputs, compiles the installer with NSIS |
| `installer/` | NSIS script, locale script, installer notice |
| `scripts/smoke-test.ps1` | CI silent-install smoke test |
| `.github/workflows/build.yml` | Manual build and publish workflow |

## Acknowledgements

- Localization resources and approach: [Lunsit/VMware-Workstation-zh_CN](https://github.com/Lunsit/VMware-Workstation-zh_CN)
- Original Chinese resources: VMware Workstation 17.6.4

## Copyright

- Code in this repository is released under the [MIT License](LICENSE), which covers only this repository's code.
- The VMware Workstation official installer and localization resource files (DLLs, tray, message files) are copyright VMware / Broadcom and are not covered by that license; use them only with a legitimately licensed local VMware Workstation.
- This project is not affiliated with Broadcom or VMware and does not impersonate official signing or distribution channels.
