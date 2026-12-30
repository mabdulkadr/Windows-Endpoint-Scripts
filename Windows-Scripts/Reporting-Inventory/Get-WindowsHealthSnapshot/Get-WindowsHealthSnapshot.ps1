<#
.SYNOPSIS
    Collects a one-shot health snapshot of the local Windows device.

.DESCRIPTION
    Read-only snapshot of the local machine:
      - Operating system name, version, build, install date, and last boot
      - Fixed disks: total size, free space, and free percentage
      - RAM: total and free physical memory
      - The five most recent installed hotfixes
      - Critical and Error events (levels 1 and 2) from the System and
        Application logs over the last 7 days: total count plus the five
        most recent entries
      - BitLocker status of the system drive, when the BitLocker cmdlets
        are available

    Every section is collected independently: a section that cannot be read
    is reported as "Not available" and never stops the snapshot.

    The snapshot object is returned to the pipeline. Use -HtmlReportPath to
    also write a simple, self-contained HTML report.

.PARAMETER HtmlReportPath
    Optional path of an HTML file to write the snapshot report to.

.EXAMPLE
    .\Get-WindowsHealthSnapshot.ps1
    Prints the snapshot and returns it as an object.

.EXAMPLE
    .\Get-WindowsHealthSnapshot.ps1 -HtmlReportPath C:\Reports\HealthSnapshot.html
    Also saves a simple HTML report of the snapshot.

.NOTES
    Author:  Mohammad Abdelkader Omar
    Version: 1.0.0
    Read-only: the script never changes any setting on the device.
    Exit codes: 0 = snapshot completed, 1 = the snapshot itself failed.
    Log file: C:\ProgramData\Get-WindowsHealthSnapshot\Logs (when writable).
#>

#Requires -Version 5.1

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$HtmlReportPath
)

$ErrorActionPreference = 'Stop'

$ScriptName = 'Get-WindowsHealthSnapshot'

# ---------------------------------------------------------------------------
# Logging: C:\ProgramData\<Script>\Logs when writable, console otherwise.
# Logging must never make the script fail.
# ---------------------------------------------------------------------------
$script:LogFile = $null
try {
    if ($env:ProgramData) {
        $logFolder = Join-Path -Path $env:ProgramData -ChildPath "$ScriptName\Logs"
        if (-not (Test-Path -Path $logFolder)) {
            New-Item -Path $logFolder -ItemType Directory -Force | Out-Null
        }
        $script:LogFile = Join-Path -Path $logFolder -ChildPath "$ScriptName-$(Get-Date -Format 'yyyyMMdd').log"
    }
}
catch {
    $script:LogFile = $null
}

function Write-Log {
    param(
        [Parameter(Mandatory = $true)][string]$Message,
        [Parameter(Mandatory = $false)][string]$Level = 'INFO'
    )
    $line = '{0} [{1}] {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Level, $Message
    if ($script:LogFile) {
        try { Add-Content -Path $script:LogFile -Value $line -ErrorAction Stop } catch { Write-Verbose 'Log write failed; continuing without file logging.' }
    }
    Write-Verbose $line
}

function ConvertTo-HtmlSafe {
    param([Parameter(Mandatory = $false)][object]$Value)
    if ($null -eq $Value) { return '' }
    return [System.Net.WebUtility]::HtmlEncode("$Value")
}

# ---------------------------------------------------------------------------
# Main (read-only). Each section is isolated in its own try/catch.
# ---------------------------------------------------------------------------
try {
    Write-Log "Starting $ScriptName on $env:COMPUTERNAME."

    $snapshot = [PSCustomObject]@{
        ComputerName       = $env:COMPUTERNAME
        CollectedAt        = Get-Date
        OperatingSystem    = 'Not available'
        OSVersion          = 'Not available'
        OSBuild            = 'Not available'
        LastBoot           = $null
        UptimeDays         = $null
        TotalRamGB         = $null
        FreeRamGB          = $null
        Disks              = @()
        RecentHotfixes     = @()
        CriticalEventCount = $null
        RecentCriticalEvents = @()
        BitLockerSystemDrive = 'Not available'
        Notes              = @()
    }
    $notes = New-Object System.Collections.ArrayList

    # --- Operating system and RAM -----------------------------------------
    try {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
        $snapshot.OperatingSystem = $os.Caption
        $snapshot.OSVersion       = $os.Version
        $snapshot.OSBuild         = $os.BuildNumber
        $snapshot.LastBoot        = $os.LastBootUpTime
        $snapshot.UptimeDays      = [math]::Round(((Get-Date) - $os.LastBootUpTime).TotalDays, 1)
        $snapshot.TotalRamGB      = [math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
        $snapshot.FreeRamGB       = [math]::Round($os.FreePhysicalMemory / 1MB, 2)
    }
    catch {
        [void]$notes.Add("OS/RAM section failed: $($_.Exception.Message)")
    }

    # --- Fixed disks ---------------------------------------------------------
    try {
        $snapshot.Disks = @(Get-CimInstance -ClassName Win32_LogicalDisk -Filter 'DriveType=3' -ErrorAction Stop | ForEach-Object {
            $freePercent = $null
            if ($_.Size -gt 0) { $freePercent = [math]::Round(($_.FreeSpace / $_.Size) * 100, 1) }
            [PSCustomObject]@{
                Drive       = $_.DeviceID
                SizeGB      = [math]::Round($_.Size / 1GB, 2)
                FreeGB      = [math]::Round($_.FreeSpace / 1GB, 2)
                FreePercent = $freePercent
            }
        })
    }
    catch {
        [void]$notes.Add("Disk section failed: $($_.Exception.Message)")
    }

    # --- Recent hotfixes -------------------------------------------------------
    try {
        $snapshot.RecentHotfixes = @(Get-HotFix -ErrorAction Stop |
            Sort-Object -Property InstalledOn -Descending |
            Select-Object -First 5 |
            ForEach-Object {
                [PSCustomObject]@{
                    HotFixID    = $_.HotFixID
                    Description = $_.Description
                    InstalledOn = $_.InstalledOn
                }
            })
    }
    catch {
        [void]$notes.Add("Hotfix section failed: $($_.Exception.Message)")
    }

    # --- Critical and Error events, last 7 days ---------------------------------
    try {
        $filter = @{
            LogName   = @('System', 'Application')
            Level     = @(1, 2)
            StartTime = (Get-Date).AddDays(-7)
        }
        $events = @(Get-WinEvent -FilterHashtable $filter -MaxEvents 500 -ErrorAction Stop)
        $snapshot.CriticalEventCount = $events.Count
        $snapshot.RecentCriticalEvents = @($events | Select-Object -First 5 | ForEach-Object {
            [PSCustomObject]@{
                TimeCreated = $_.TimeCreated
                LogName     = $_.LogName
                Level       = $_.LevelDisplayName
                Provider    = $_.ProviderName
                Id          = $_.Id
            }
        })
    }
    catch {
        [void]$notes.Add("Event log section failed: $($_.Exception.Message)")
    }

    # --- BitLocker (system drive) -------------------------------------------------
    try {
        if (Get-Command -Name Get-BitLockerVolume -ErrorAction SilentlyContinue) {
            $volume = Get-BitLockerVolume -MountPoint $env:SystemDrive -ErrorAction Stop
            $snapshot.BitLockerSystemDrive = "Protection: $($volume.ProtectionStatus); Encryption: $($volume.VolumeStatus)"
        }
        else {
            [void]$notes.Add('BitLocker cmdlets are not available on this device.')
        }
    }
    catch {
        [void]$notes.Add("BitLocker section failed: $($_.Exception.Message)")
    }

    $snapshot.Notes = @($notes)

    # --- Console output ---------------------------------------------------------
    $snapshot | Format-List | Out-String | Write-Output
    if ($snapshot.Disks.Count -gt 0) {
        $snapshot.Disks | Format-Table -AutoSize | Out-String | Write-Output
    }

    # --- Optional HTML report -----------------------------------------------------
    if ($HtmlReportPath) {
        $diskRows = ($snapshot.Disks | ForEach-Object {
            '<tr><td>{0}</td><td>{1}</td><td>{2}</td><td>{3}</td></tr>' -f (ConvertTo-HtmlSafe $_.Drive), $_.SizeGB, $_.FreeGB, $_.FreePercent
        }) -join "`n"
        $hotfixRows = ($snapshot.RecentHotfixes | ForEach-Object {
            '<tr><td>{0}</td><td>{1}</td><td>{2}</td></tr>' -f (ConvertTo-HtmlSafe $_.HotFixID), (ConvertTo-HtmlSafe $_.Description), $_.InstalledOn
        }) -join "`n"
        $eventRows = ($snapshot.RecentCriticalEvents | ForEach-Object {
            '<tr><td>{0}</td><td>{1}</td><td>{2}</td><td>{3}</td><td>{4}</td></tr>' -f $_.TimeCreated, (ConvertTo-HtmlSafe $_.LogName), (ConvertTo-HtmlSafe $_.Level), (ConvertTo-HtmlSafe $_.Provider), $_.Id
        }) -join "`n"
        $notesHtml = ($snapshot.Notes | ForEach-Object { '<li>{0}</li>' -f (ConvertTo-HtmlSafe $_) }) -join "`n"

        $html = @"
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Windows Health Snapshot - $(ConvertTo-HtmlSafe $snapshot.ComputerName)</title>
<style>
body { font-family: Segoe UI, Arial, sans-serif; margin: 24px; color: #1f2937; }
h1 { font-size: 20px; } h2 { font-size: 16px; margin-top: 24px; }
table { border-collapse: collapse; } td, th { border: 1px solid #d1d5db; padding: 4px 10px; text-align: left; }
</style>
</head>
<body>
<h1>Windows Health Snapshot - $(ConvertTo-HtmlSafe $snapshot.ComputerName)</h1>
<p>Collected at: $($snapshot.CollectedAt)</p>
<h2>System</h2>
<table>
<tr><th>Operating system</th><td>$(ConvertTo-HtmlSafe $snapshot.OperatingSystem)</td></tr>
<tr><th>Version / Build</th><td>$(ConvertTo-HtmlSafe $snapshot.OSVersion) / $(ConvertTo-HtmlSafe $snapshot.OSBuild)</td></tr>
<tr><th>Last boot</th><td>$($snapshot.LastBoot)</td></tr>
<tr><th>Uptime (days)</th><td>$($snapshot.UptimeDays)</td></tr>
<tr><th>RAM total / free (GB)</th><td>$($snapshot.TotalRamGB) / $($snapshot.FreeRamGB)</td></tr>
<tr><th>BitLocker (system drive)</th><td>$(ConvertTo-HtmlSafe $snapshot.BitLockerSystemDrive)</td></tr>
<tr><th>Critical/Error events (7 days)</th><td>$($snapshot.CriticalEventCount)</td></tr>
</table>
<h2>Disks</h2>
<table>
<tr><th>Drive</th><th>Size GB</th><th>Free GB</th><th>Free %</th></tr>
$diskRows
</table>
<h2>Recent hotfixes</h2>
<table>
<tr><th>HotFix</th><th>Description</th><th>Installed on</th></tr>
$hotfixRows
</table>
<h2>Recent critical/error events</h2>
<table>
<tr><th>Time</th><th>Log</th><th>Level</th><th>Provider</th><th>Id</th></tr>
$eventRows
</table>
<h2>Notes</h2>
<ul>
$notesHtml
</ul>
</body>
</html>
"@
        $html | Out-File -FilePath $HtmlReportPath -Encoding UTF8 -ErrorAction Stop
        Write-Log "HTML report written to $HtmlReportPath"
    }

    Write-Log 'Snapshot completed.' -Level 'SUCCESS'
    $snapshot | Write-Output
    exit 0
}
catch {
    Write-Log "Snapshot failed: $($_.Exception.Message)" -Level 'ERROR'
    exit 1
}
