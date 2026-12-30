# Contributing to VMwareWorkstation-zh_CN

Thanks for your interest in improving the VMware Workstation Simplified
Chinese installer. This document explains how to build, what to check before
opening a pull request, and the conventions this repository follows.

## Repository layout

| Path | Purpose |
| --- | --- |
| `versions.json` | All version data: official package, localization resources, hashes, readiness |
| `build.ps1` | Downloads and verifies inputs, compiles the installer with NSIS |
| `installer/` | NSIS script, locale script, installer notice |
| `scripts/smoke-test.ps1` | CI silent-install smoke test |
| `README*.md` | User documentation in five languages |

## Development setup

You need Windows and [NSIS 3](https://nsis.sourceforge.io/) (`choco install nsis -y`).

```powershell
git clone https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN.git
cd VMwareWorkstation-zh_CN
./build.ps1 -Version 26H2
```

The build downloads the official installer from the `official` release and
the pinned zh_CN resources, verifies every size and SHA256, and produces
`dist/VMware-Workstation-Full-<version>-<build>.exe` plus `SHA256SUMS.txt`.

## Before you open a pull request

- PowerShell scripts parse cleanly and pass PSScriptAnalyzer (Error/Warning).
- The NSIS script compiles with `makensis` without warnings.
- The workflow passes actionlint.
- Behavior changes are verified by a real silent install where possible;
  state honestly what was and was not tested (CI runner vs. real machine).

## Code conventions

- **Version data lives in `versions.json` only.** Do not hard-code version
  labels, builds, URLs or hashes in scripts, NSIS or workflows. Adding a
  version means adding one config entry (see README, "Adding a new version").
- **Never reuse another version's resources.** An entry that is not ready
  (`ready: false` or missing fields) must fail the build with a clear list
  of what is missing.
- **Comments explain Why, not What.** One line, in English, only where the
  reasoning is not obvious from the code: complex logic, compatibility
  quirks, risks, and decisions. Keep license and security headers intact.
  Comment-only changes must never alter logic.
- **No binaries in git.** Official installers, DLLs and built executables
  are downloaded at build time and verified by SHA256; `.gitignore` enforces
  this.
- **No secrets.** Passwords, tokens and certificates must never be committed,
  including in tests, docs and commit messages.
- **Keep all five READMEs in sync**, fully translated, no English fallback.

## Release process

Releases are separate from pushing code. The `Build zh_CN installer`
workflow is manual-only: pick a version, it builds, smoke-tests a silent
install, and publishes the Chinese installer to the release named after the
version label, keeping the official file name. The `official` release holds
official installers as build inputs only.
