# Security Policy

## Supported versions

Only the latest published Chinese installer for each VMware version is
supported with security fixes. Please update to the newest build before
reporting an issue to check whether it is already fixed.

| Version | Supported |
| --- | --- |
| Latest release per version label | ✅ |
| Older builds | ❌ |

## Reporting a vulnerability

Please **do not open a public issue** for a security problem.

Report it privately through GitHub's private vulnerability reporting:
**Security → Report a vulnerability** on this repository
(<https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN/security/advisories/new>).

Include as much of the following as you can:

- Installer version label and build (for example 26H2, 26.5.0 build 25993741)
- Windows version and architecture
- Steps to reproduce, and the impact you believe it has
- Relevant output or logs, **with secrets removed** — passwords, tokens and
  subscription URLs must never be included

You can expect an acknowledgement, an assessment of the report, and — for
confirmed issues — a fix in a new build, with credit in the release notes
unless you prefer to stay anonymous. Please give the maintainer a reasonable
window to ship a fix before disclosing publicly.

## Security model notes

- The installer runs elevated, silently installs the official VMware build,
  copies localization resources into the install directory, and writes the
  current user's `pref.locale`. Treat it with the same care as any
  administrator installer.
- Build inputs are pinned by size and SHA256 in `versions.json`; a mismatch
  aborts the build. Downloads should be verified against `SHA256SUMS.txt`
  in the same release before running.
- The installer is unsigned (localization invalidates Broadcom's signature
  and it cannot be restored). SmartScreen "unknown publisher" prompts are
  expected; hash verification is the integrity check.
- This is an unofficial project, not affiliated with Broadcom or VMware.
  Vulnerabilities in VMware Workstation itself should be reported to
  Broadcom through their official channels.
