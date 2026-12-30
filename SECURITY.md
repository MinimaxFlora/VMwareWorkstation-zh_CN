# Security Policy

## Supported versions

Only the latest published Chinese pack for each VMware version is
supported. Please update to the newest pack before reporting an issue.

| Version | Supported |
| --- | --- |
| Latest release per version label | ✅ |
| Older builds | ❌ |

## Reporting a vulnerability

Please **do not open a public issue** for a security problem. Report it
privately through GitHub's private vulnerability reporting:
**Security → Report a vulnerability** on this repository
(<https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/security/advisories/new>).

Include the pack version label and build (for example 26H2, 26.5.0 build
25993741), Windows version, steps to reproduce, and relevant output with
secrets removed.

## Security model notes

- The pack is plain file replacement: no installer and no script runs.
  Verify the zip against `SHA256SUMS.txt` in the same release, and the
  files inside against the pack's own `SHA256SUMS.txt`, before copying.
- `vmwarebase.dll` and `vmnetcfg.exe` in the pack are pre-patched for the
  Virtual Network Editor localization, so their Broadcom signatures are
  invalid and antivirus false positives are possible. Patch data is pinned
  per build in `versions.json`; a version mismatch must never be copied.
- This is an unofficial project, not affiliated with Broadcom or VMware.
  Vulnerabilities in VMware Workstation itself should be reported to
  Broadcom through their official channels.
