# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `Get-WindowsHealthSnapshot` (Reporting-Inventory): read-only one-shot health snapshot of the local device — OS and build, disks, RAM, five most recent hotfixes, Critical/Error events from the last 7 days, and BitLocker state — returned as an object with an optional self-contained HTML report.

### Fixed

- `Invoke-SCCMActions.ps1` (v2.1.1): replaced the PowerShell 7-only null-coalescing operator (`??`) in the inventory action display with a PS 5.1-compatible `ContainsKey`/if expression; the ConfigMgr action GUIDs are now commented as public Microsoft schedule IDs.

### Changed

- Documentation standardised to the unified layout: README restructured (Overview / Features / Requirements / Installation / Usage / Examples / Index / Safety / Logging & Exit Codes), badge row reduced to the standard set, category links corrected to the real `Windows-Scripts/` paths, broken issue link fixed, and this CHANGELOG plus CONTRIBUTING.md introduced. (2026-12-29)
- `Invoke-RunAsAdmin` README: added a Safety section documenting that elevation happens only through the Windows UAC consent prompt.

> For the project history before this file was introduced, see the Git commit history.
