# AGENTS.md

Instructions for AI agents working in this repository.

## What this project is

`VMwareWorkstation-zh_CN` packages VMware Workstation with a Simplified
Chinese UI as a single installer per version. The official installer is
embedded, run silently, then zh_CN resources, the tray strategy,
`pref.locale = "zh_CN"` and the per-build Virtual Network Editor patch
are applied. This is an unofficial project, not affiliated with Broadcom
or VMware.

## Layout

- `versions.json` — all version data: official package, localization
  resources, hashes, readiness. The single source of truth.
- `build.ps1` — downloads and verifies inputs, compiles with NSIS.
- `installer/` — NSIS script, locale script, installer notice.
- `scripts/smoke-test.ps1` — CI silent-install smoke test.
- `scripts/merge-vmsg.py` — generates each version's `vmware.vmsg` from
  the official package's target key set (100% coverage, placeholders).
- `installer/Apply-Patches.ps1` — Virtual Network Editor patch apply and
  restore, gated on pinned original hashes.
- `localization/vmsg-manual.json` — manual translations for keys with no
  published Chinese text.
- `README.md` + `README.en.md` / `README.zh-TW.md` / `README.ja.md` /
  `README.ko.md` — five-language user docs; keep all five in sync, fully
  translated, no English fallback.

## Hard rules

- Version data lives in `versions.json` only; never hard-code labels,
  builds, URLs or hashes elsewhere. Adding a version means adding one
  config entry.
- Never reuse another version's package or resources without documented
  per-build evidence (resource ID and vmsg key-set comparison recorded in
  `versions.json`). An entry that is not ready must fail the build,
  listing what is missing.
- Official installers live in the `official` release as build inputs;
  Chinese installers publish to the release named after the version label,
  keeping the official file name.
- No binaries in git; inputs are downloaded at build time and verified by
  size and SHA256.
- Comments: Clean Code style, one line, English, explaining **Why** not
  What; only for complex logic, compatibility quirks, risks, and decisions.
  Preserve license/security headers. Comment cleanups never change logic.
- Never record or commit secrets (passwords, tokens, certificates),
  including in docs and commit messages.
- The installer stays unsigned; do not add code-signing logic or
  self-signed certificates. Ship `SHA256SUMS.txt` and the SmartScreen note.
- `vmwarebase.dll` / `vmnetcfg.exe` patching is limited to the Virtual
  Network Editor localization, located and verified per build (unique
  pattern, pinned original/patched hashes, backup and restore, skip on
  hash mismatch). No SLIC/MSDM/Mac unlock, no component removal.
- Pushing, triggering builds, tagging and publishing are separate gates;
  do each only on the maintainer's explicit instruction for that step.
- Report honestly what was verified and what was not (CI runner vs. real
  machine). Never claim real-machine confirmation from local tests.
