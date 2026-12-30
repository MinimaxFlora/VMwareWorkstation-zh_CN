## Summary

<!-- What does this change, and why? Link related issues, e.g. Fixes #123. -->

## Type of change

- [ ] Bug fix
- [ ] New VMware version support
- [ ] Documentation or translation
- [ ] CI / repository maintenance
- [ ] Other:

## Testing

<!-- Be specific and honest: local compile, CI smoke test, or real machine? -->

- [ ] PowerShell scripts parse and pass PSScriptAnalyzer
- [ ] NSIS script compiles without warnings
- [ ] Workflow passes actionlint
- [ ] Silent install tested — environment and VMware version:
- [ ] Not tested on a real machine (explain why)

## Safety checklist

- [ ] Version data changed only in `versions.json`; no hard-coded labels,
      builds, URLs or hashes elsewhere
- [ ] No other version's package or resources reused; incomplete entries
      still fail the build clearly
- [ ] No binaries (official installer, DLLs, built exe) committed
- [ ] No secrets (passwords, tokens, certificates) in code, docs, or logs
- [ ] No SLIC/MSDM/Mac unlock or component removal; any `vmwarebase.dll` patch stays limited to the per-build Virtual Network Editor localization

## Documentation

- [ ] README.md updated, or no user-facing change
- [ ] `CHANGELOG.md` updated, or no notable change
