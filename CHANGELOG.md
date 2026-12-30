# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- 26H1 version entry placeholder in `versions.json` and workflow version
  choice; builds fail clearly until its official installer and matching
  zh_CN resources are provided.

## [26H2] - 2026-12-30

### Added

- Single-file Simplified Chinese installer for VMware Workstation Pro 26H2
  (26.5.0 build 25993741): silent official install, zh_CN language files,
  Chinese tray, `pref.locale = "zh_CN"`, backup and restore on uninstall.
- Parameterized build system: `versions.json`, `build.ps1 -Version`,
  manual GitHub Actions workflow with version choice, silent-install smoke
  test, and publishing to the per-version release.
- `official` release holding official installers as build inputs.
