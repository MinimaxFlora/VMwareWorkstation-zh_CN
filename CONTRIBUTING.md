# Contributing to VMwareWorkstation-zh_CN

Thanks for your interest in improving the VMware Workstation Simplified
Chinese replacement packs.

## Repository layout

| Path | Purpose |
| --- | --- |
| `versions.json` | All version data: official package, localization resources, patch data, hashes |
| `scripts/package.py` | Builds each version's pack zip |
| `scripts/merge-vmsg.py` | Generates and verifies `vmware.vmsg` per version |
| `README.md` | Chinese user documentation |

## Development setup

You need Python 3 and 7-Zip.

```bash
git clone https://github.com/MinimaxFlora/VMwareWorkstation-zh_CN.git
cd VMwareWorkstation-zh_CN
python3 scripts/package.py 26H2
python3 -m unittest discover -s tests -v
```

Packaging downloads or reuses cached inputs, verifies every size and
SHA256 against `versions.json`, and produces
`dist/VMware-Workstation-<version>-zh_CN.zip`. There is no CI workflow;
packaging and publishing are manual.

## Conventions

- **Version data lives in `versions.json` only.** Do not hard-code version
  labels, builds, URLs or hashes in scripts.
- **Never reuse another version's resources** without documented per-build
  evidence recorded in `versions.json`.
- **Comments explain Why, not What.** One line, in English, only where the
  reasoning is not obvious.
- **No binaries in git.** Official installers and DLLs are verified inputs,
  never committed.
- **No secrets** in code, tests, docs or commit messages.
- **Keep README.md current** with every user-visible change, and state
  honestly what was and was not tested.

## Release process

Releases are separate from pushing code. Each version's pack zip is
uploaded manually to the release named after the version label; the
`official` release holds official installers only.
