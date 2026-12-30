<div align="center">

# 💻 Get-WindowsHealthSnapshot

**Read-only one-shot health snapshot of the local Windows device: OS, disks, RAM, recent hotfixes, critical events, and BitLocker state.**

Returns a snapshot object to the pipeline and can also write a simple, self-contained HTML report.

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](https://learn.microsoft.com/en-us/powershell/)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11-0F172A?style=for-the-badge)](#%EF%B8%8F-requirements)
[![License](https://img.shields.io/badge/License-MIT-F59E0B?style=for-the-badge)](#-license)
[![Version](https://img.shields.io/badge/Version-1.0.0-334155?style=for-the-badge)](#-overview)

</div>

---

# 📖 Overview

**Get-WindowsHealthSnapshot** is the first script to run on a device you know nothing about: a support call, a returned laptop, or a pre-upgrade check. In one run it collects the operating system and build, disk space, memory, the five most recent hotfixes, the count and latest Critical/Error events from the last 7 days, and the BitLocker state of the system drive.

Every section is collected independently — a section that cannot be read is listed in the snapshot Notes instead of stopping the run.

---

# ✨ Features

* OS caption, version, build, last boot, and uptime
* All fixed disks with size, free space, and free percentage
* Total and free physical RAM
* Five most recent installed hotfixes
* Critical and Error events (levels 1–2, System and Application, last 7 days): total count plus the five most recent
* BitLocker protection and encryption state of the system drive, when the BitLocker cmdlets are available
* Optional self-contained HTML report with `-HtmlReportPath`; snapshot object returned to the pipeline

---

# 📂 Project Structure

```text
Get-WindowsHealthSnapshot
│
├── Get-WindowsHealthSnapshot.ps1
└── README.md
```

---

# 🚀 Usage

### Basic

```powershell
.\Get-WindowsHealthSnapshot.ps1
```

### Help

```powershell
Get-Help .\Get-WindowsHealthSnapshot.ps1 -Full
```

### With HTML Report

```powershell
.\Get-WindowsHealthSnapshot.ps1 -HtmlReportPath C:\Reports\HealthSnapshot.html
```

# ⚙️ Parameters

| Parameter | Default | Description |
| --- | --- | --- |
| `-HtmlReportPath` | none | Optional path of an HTML file to write the snapshot report to |

### Exit Codes

* `0` = snapshot completed
* `1` = the snapshot itself failed

# ⚙️ Requirements

### Operating System
* Windows 10 / Windows 11 (also runs on Windows Server)

### PowerShell
* Windows PowerShell 5.1

### Permissions
* Standard user is enough for most sections. Reading the full event logs and BitLocker state can require an elevated session; unreadable sections are reported in the snapshot Notes.

### Logging
* `C:\ProgramData\Get-WindowsHealthSnapshot\Logs\` (when writable)

---

# 🛡 Operational Notes

* Strictly read-only: the script never changes any setting.
* The event query is capped at 500 events so a device with a flooded log stays fast; on such a device the count reflects the cap, not the true total.

---

## 👤 Author
**Mohammad Abdelkader Omar**
GitHub: [@mabdulkadr](https://github.com/mabdulkadr)
Website: [momar.tech](https://momar.tech)

## 📜 License
This project is licensed under the [MIT License](https://opensource.org/licenses/MIT).

---

## ⚠ Disclaimer

These tools are provided as-is with no warranty of any kind. Test generated tools in a staging environment before deploying to production. The authors assume no liability for any damage or data loss resulting from their use.
