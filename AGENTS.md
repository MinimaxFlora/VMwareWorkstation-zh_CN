# AGENTS.md

Instructions for AI agents working in this repository.

## What this project is

`VMwareWorkstation-zh_CN` ships per-version Simplified Chinese replacement
packs (zip) for VMware Workstation 26H1 / 26H1u1 / 26H2. The user installs
the official build, copies the pack over the install directory, and sets
`pref.locale = "zh_CN"`. No installer, no apply script, no CI workflow.
Unofficial project, not affiliated with Broadcom or VMware.

## Layout

- `versions.json` — all version data: official package, localization
  resources, patch data, hashes. The single source of truth.
- `scripts/package.py` — builds each version's zip: verifies inputs,
  merges `vmware.vmsg`, pre-patches `vmwarebase.dll` / `vmnetcfg.exe`.
- `scripts/merge-vmsg.py` — generates each version's `vmware.vmsg` from
  the official package's target key set (100% coverage, placeholders).
- `localization/vmsg-manual.json` — manual translations for keys with no
  published Chinese text.
- `README.md` — Chinese user docs (the only README, by maintainer decision).

## Hard rules

- Version data lives in `versions.json` only; never hard-code labels,
  builds, URLs or hashes elsewhere. Adding a version means adding one
  config entry.
- Never reuse another version's package or resources without documented
  per-build evidence (resource ID and vmsg key-set comparison recorded in
  `versions.json`).
- Official installers live in the `official` release; each version's
  Chinese pack zip publishes to the release named after the version label.
- No binaries in git; inputs are downloaded/cached at package time and
  verified by size and SHA256.
- Comments: Clean Code style, one line, English, explaining **Why** not
  What; only for complex logic, compatibility quirks, risks, and decisions.
- Never record or commit secrets (passwords, tokens, certificates).
- Patched files stay unsigned; do not add code-signing logic. Ship
  `SHA256SUMS.txt` and the signature/antivirus note.
- `vmwarebase.dll` / `vmnetcfg.exe` patching is limited to the Virtual
  Network Editor localization, located and verified per build (unique
  pattern, pinned original/patched hashes). No SLIC/MSDM/Mac unlock, no
  component removal.
- Pushing, tagging and publishing are separate gates; do each only on the
  maintainer's explicit instruction for that step.
- Report honestly what was verified and what was not. Never claim
  real-machine confirmation from local tests.
