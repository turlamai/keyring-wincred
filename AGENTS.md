# Maintainer guide

- Implement the Windows system store backend against the public Racket keyring interface.
- Keep credential values out of diagnostics. Report unavailable or denied access explicitly.
- Use synthetic credentials in an isolated namespace for Windows acceptance.
- Keep legacy DPAPI migration in the consuming products.
- Keep both READMEs in sync. Ship public API changes with reference docs and tests.
- Before release, verify clean package install, tests, dependency declarations and documentation.
- Record decisions and consumer adoption evidence in the implementation issue.
