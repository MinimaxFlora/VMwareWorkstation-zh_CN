# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Changed

- Tutorial literal re-test on Windows CI found the stop commands could
  error out or leave `vmwarebase.dll` locked: they now also end the USB
  arbitrator / NAT / DHCP processes, ignore missing or already-stopped
  services, and wait 5 seconds for files to unlock. Tutorial also
  clarifies elevated PowerShell, nested unzip folders, excluding the
  two .txt files when copying, opening preferences.ini with notepad,
  hidden tray icons and the network editor UAC prompt.

- Switched from single-file Chinese installers to per-version Simplified
  Chinese replacement packs (zip) for 26H1, 26H1u1 and 26H2: install the
  official build, copy the pack over the install directory, set
  `pref.locale = "zh_CN"`. No installer, no apply script, no CI workflow.
- Each pack mirrors the install directory: `messages/zh_CN` language
  files with per-build generated `vmware.vmsg` at 100% target-key
  coverage, Chinese tray where needed, and pre-patched `vmwarebase.dll` /
  `vmnetcfg.exe` for the Virtual Network Editor, all hash-pinned per build.
- `scripts/package.py` builds the packs locally; publishing is manual.
- Install-order documentation clarified after a real-machine report:
  reboot first when the official installer asks (exit code 3010), verify
  the English build starts, then copy the pack; mixed-version official
  files (entry-point error in `vmwarecui.dll`) need a repair install.
- Documentation no longer tells users to quit via the tray icon: its
  Exit entry is greyed out while the main window is open, a VM runs in
  the background, or the tray is service-hosted. Tutorial, README and
  in-pack instructions now close the main window, then stop processes
  and services from an elevated PowerShell before copying, and start
  the services again afterwards.
- Virtual Network Editor patch now forces the zh-CN language ID instead
  of only removing the locale short-circuit, so it shows Chinese even
  when the Windows user language is not Chinese (verified in CI).
