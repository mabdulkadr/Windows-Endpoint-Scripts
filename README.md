<div align="center">

# Windows-Endpoint-Scripts

**PowerShell scripts for Windows endpoint management and maintenance**

مجموعة سكربتات PowerShell لإدارة وصيانة أجهزة Windows: النظام والشبكة وGroup Policy والأمان والتقارير.

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](https://learn.microsoft.com/en-us/powershell/)
[![Platform](https://img.shields.io/badge/Platform-Windows-0F172A?style=for-the-badge)](https://www.microsoft.com/windows)
[![License](https://img.shields.io/badge/License-MIT-F59E0B?style=for-the-badge)](LICENSE)
[![CI](https://github.com/mabdulkadr/Windows-Endpoint-Scripts/actions/workflows/ci.yml/badge.svg)](https://github.com/mabdulkadr/Windows-Endpoint-Scripts/actions/workflows/ci.yml)

</div>

## Overview

Windows-Endpoint-Scripts is an enterprise Windows administration toolkit with 70 PowerShell tools in 9 categories, stored under `Windows-Scripts/`. Each script lives in its own folder with a dedicated README.md, which keeps documentation and deployment isolated. Built for helpdesk, endpoint management, and IT operations teams managing Intune / SCCM / Active Directory / M365 fleets.

## Features

- Nine categories: System-Maintenance (19), Endpoint-Management (8), GroupPolicy (6), Network (8), Identity-Access (4), Reporting-Inventory (10), Security-Compliance (7), Software-Deployment (3), Utilities-Tools (5).
- Each of the 70 tools lives in `Windows-Scripts/<Category>/<ScriptName>/` with a `README.md`.
- Names use Verb-Noun PascalCase with no spaces or double extensions.
- The tools run from the command line on PowerShell 5.1 with no GUI dependencies, and STA is not required.
- Exit codes are 0/1/2, and the tools support the SYSTEM context for Intune.

## Requirements

| Item | Requirement |
| --- | --- |
| OS | Windows 10 21H2+ / Windows 11 22H2-24H2 / Server 2019+ |
| PowerShell | 5.1+ |
| Permissions | Standard user for inventory/reporting; Administrator for system/GPO/firewall/deployment |
| Modules | `ActiveDirectory` (AD tools), `Microsoft.Graph` (M365 report); see per-script README |

## Installation

```powershell
git clone https://github.com/mabdulkadr/Windows-Endpoint-Scripts.git
```

## Usage

Run a single tool from its folder under `Windows-Scripts/`:

```powershell
# System
.\Windows-Scripts\System-Maintenance\Repair-WindowsImage\Repair-WindowsImage.ps1

# Network
.\Windows-Scripts\Network\Clear-DnsCache\Clear-DnsCache.ps1
.\Windows-Scripts\Network\Test-NetworkLatency\Test-NetworkLatency.ps1 -Target "8.8.8.8"

# Identity
.\Windows-Scripts\Identity-Access\New-LocalUserBulk\New-LocalUserBulk.ps1 -CsvPath ".\users.csv" -WhatIf

# Endpoint
.\Windows-Scripts\Endpoint-Management\Invoke-SCCMActions\Invoke-SCCMActions.ps1
```

Help per script:

```powershell
Get-Help .\Windows-Scripts\System-Maintenance\Clear-TempCache\Clear-TempCache.ps1 -Full
Get-Content .\Windows-Scripts\Network\Clear-DnsCache\README.md
```

## Examples

- **Preview a bulk change:** run `New-LocalUserBulk.ps1 -CsvPath ".\users.csv" -WhatIf` to validate a user import before creating any account.
- **Check connectivity:** run `Test-NetworkLatency.ps1 -Target "8.8.8.8"` (public DNS target; pass `-Target` to use your own gateway or server).

## Index

| Category | Tools | Path |
| --- | ---: | --- |
| System-Maintenance | 19 | [System-Maintenance](./Windows-Scripts/System-Maintenance/) |
| Endpoint-Management | 8 | [Endpoint-Management](./Windows-Scripts/Endpoint-Management/) |
| GroupPolicy | 6 | [GroupPolicy](./Windows-Scripts/GroupPolicy/) |
| Network | 8 | [Network](./Windows-Scripts/Network/) |
| Identity-Access | 4 | [Identity-Access](./Windows-Scripts/Identity-Access/) |
| Reporting-Inventory | 10 | [Reporting-Inventory](./Windows-Scripts/Reporting-Inventory/) |
| Security-Compliance | 7 | [Security-Compliance](./Windows-Scripts/Security-Compliance/) |
| Software-Deployment | 3 | [Software-Deployment](./Windows-Scripts/Software-Deployment/) |
| Utilities-Tools | 5 | [Utilities-Tools](./Windows-Scripts/Utilities-Tools/) |

Project structure (categories under `Windows-Scripts/`):

```text
Windows-Endpoint-Scripts/
|
|-- README.md
|-- LICENSE
`-- Windows-Scripts/
    |-- System-Maintenance/            # 19 tools
    |   |-- Clear-PrintQueue/
    |   |-- Clear-TempCache/
    |   |-- Disable-FastStartup/
    |   |-- Enable-FastStartup/
    |   |-- Enable-SystemRestore/
    |   |-- Get-USBDeviceHistory/
    |   |-- Invoke-PCMaintenance/
    |   |-- Invoke-SystemCleanup/
    |   |-- Invoke-WindowsUpdate/
    |   |-- Optimize-WindowsSettings/
    |   |-- Remove-WindowsBloatware/
    |   |-- Repair-TimeService/
    |   |-- Repair-WindowsImage/
    |   |-- Repair-WindowsStore/
    |   |-- Repair-WindowsUpdate/
    |   |-- Reset-NetworkStack/
    |   |-- Reset-PrintSpooler/
    |   |-- Restart-Explorer/
    |   `-- Watch-DiskSpace/
    |-- Endpoint-Management/            # 8 tools
    |   |-- Get-EnrollmentStatus/
    |   |-- Get-IntuneDeviceDiagnostics/
    |   |-- Invoke-IntuneReenrollment/
    |   |-- Invoke-SCCMActions/
    |   |-- Invoke-Win32AppReinstall/
    |   |-- Repair-IntuneManagementExtension/
    |   |-- Restart-ConfigMgrService/
    |   `-- Restart-IntuneService/
    |-- GroupPolicy/                    # 6 tools
    |   |-- Backup-LocalGPO/
    |   |-- Export-GPResult/
    |   |-- Get-AppliedGPO/
    |   |-- Invoke-RegistryPolicyAudit/
    |   |-- Reset-LocalGPO/
    |   `-- Restore-LocalGPO/
    |-- Network/                        # 8 tools
    |   |-- Clear-DnsCache/
    |   |-- Disable-IPv6/
    |   |-- Disable-WindowsFirewall/
    |   |-- Get-OpenPorts/
    |   |-- Get-TLSConfiguration/
    |   |-- Reset-WindowsFirewall/
    |   |-- Reset-Winsock/
    |   `-- Test-NetworkLatency/
    |-- Identity-Access/                # 4 tools
    |   |-- Disable-InactiveComputers/
    |   |-- New-LocalUserBulk/
    |   |-- Repair-DomainTrust/
    |   `-- Repair-DomainTrustStandalone/
    |-- Reporting-Inventory/            # 10 tools
    |   |-- Export-InstalledApplications/
    |   |-- Get-BatteryHealth/
    |   |-- Get-BrowserExtensionInventory/
    |   |-- Get-CertificateHealthReport/
    |   |-- Get-CertificateSummary/
    |   |-- Get-ComplianceReport/
    |   |-- Get-LocalUsersAndGroups/
    |   |-- Get-PatchComplianceReport/
    |   |-- Get-StartupTasks/
    |   `-- Get-SystemInventory/
    |-- Security-Compliance/            # 7 tools
    |   |-- Enable-BitLocker/
    |   |-- Get-BitLockerStatus/
    |   |-- Get-DefenderHealth/
    |   |-- Get-LAPSStatus/
    |   |-- Install-Sysmon/  (+ Config/sysmonconfig.xml)
    |   |-- Remove-RevokedRootCertificate/
    |   `-- Test-SecureBoot/
    |-- Software-Deployment/            # 3 tools
    |   |-- Get-StoreAppInventory/
    |   |-- Install-Fonts/
    |   `-- Uninstall-Fonts/
    `-- Utilities-Tools/                # 5 tools
        |-- Find-LargeFiles/
        |-- Get-LocalAdminReport/
        |-- Get-ScheduledTaskReport/
        |-- Invoke-RemoteCommand/
        `-- Invoke-RunAsAdmin/
```

Rule: every script folder contains exactly `<ScriptName>.ps1` + `README.md` (+ bundled assets where needed). No loose files at category level.

## Safety

- Test with `-WhatIf` in a staging OU before production.
- Per-script README documents parameters, exit codes, and bundled assets.
- Sysmon deployment requires reboot to activate driver.
- `Invoke-RunAsAdmin` launches commands elevated only through the Windows UAC consent prompt — see its README's Safety notes.

## Logging & Exit Codes

- Exit codes are `0 = success / 1 = failure / 2 = script error` across the toolkit.
- Logs are written under `C:\ProgramData\WindowsScripts\Logs\` (per-script details in each README).

## Changelog

See [CHANGELOG.md](CHANGELOG.md). Latest: `Invoke-SCCMActions.ps1` PS 5.1 compatibility fix (removed the PS7-only `??` operator); README links corrected to the real `Windows-Scripts/` paths; documentation standardised (2026-12-29).

## Contributing

Contributions are welcome — see [CONTRIBUTING.md](CONTRIBUTING.md). Report issues at [github.com/mabdulkadr/Windows-Endpoint-Scripts/issues](https://github.com/mabdulkadr/Windows-Endpoint-Scripts/issues).

## License

This project is licensed under the [MIT License](LICENSE).

## Author

**Mohammad Abdelkader Omar** — [momar.tech](https://www.momar.tech/) · Tool page: [Windows Scripts on momar.tech](https://www.momar.tech/p/windows-scripts-tool.html) · GitHub: [@mabdulkadr](https://github.com/mabdulkadr)

---

## Disclaimer

This toolkit and every script it contains are provided as-is with no warranty of any kind. Test generated tools in a staging environment before deploying to production. The authors assume no liability for any damage or data loss resulting from their use.

<div align="center">

**If this toolkit saves you time, star the repo — it helps others find it.**

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20A%20Coffee-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://www.buymeacoffee.com/mabdulkadrx)

Built with [**PowerShell Enterprise Admin**](https://github.com/mabdulkadr/powershell-enterprise-admin)

</div>
