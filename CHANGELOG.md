# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Simplified Chinese installers for 25H2, 25H2u1, 26H1 and 26H1u1, and a
  rebuilt 26H2 installer, all with full-surface localization: Chinese
  installer wizard, main UI, per-build generated `vmware.vmsg` with 100%
  target-key coverage, system tray, Virtual Network Editor and Chinese
  uninstall entry.
- Per-build Virtual Network Editor patch: `vmwarebase.dll` language-check
  NOP and `vmnetcfg.exe` Chinese dialog title, applied only when the
  pinned original hashes match, with backup and restore on uninstall.
- `scripts/merge-vmsg.py` generating each version's `vmware.vmsg` from the
  official package's target key set, plus local unit tests for the merge
  and patch restore logic.

### Changed

- 25H2 / 25H2u1 install to `Program Files (x86)` by default and keep the
  official tray, which already carries Simplified Chinese resources;
  26H1 likewise keeps its official Chinese tray.

## [26H2] - 2026-12-30

### Added

- Single-file Simplified Chinese installer for VMware Workstation Pro 26H2
  (26.5.0 build 25993741): silent official install, zh_CN language files,
  Chinese tray, `pref.locale = "zh_CN"`, backup and restore on uninstall.
- Parameterized build system: `versions.json`, `build.ps1 -Version`,
  manual GitHub Actions workflow with version choice, silent-install smoke
  test, and publishing to the per-version release.
- `official` release holding official installers as build inputs.
