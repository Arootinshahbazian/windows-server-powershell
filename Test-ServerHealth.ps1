<#
.SYNOPSIS
  Quick read-only health check for Windows Server: disks, memory, automatic services, pending reboot,
  time sync and recent critical events.
.EXAMPLE
  .\Test-ServerHealth.ps1
  .\Test-ServerHealth.ps1 -DiskWarnPercent 80
#>
param([int]$DiskWarnPercent = 85)

$issues = 0
function Ok($m)   { Write-Host "[OK]   $m" -ForegroundColor Green }
function Warn($m) { Write-Host "[WARN] $m" -ForegroundColor Yellow; $script:issues++ }

Write-Host "== $env:COMPUTERNAME  $(Get-Date -Format 'yyyy-MM-dd HH:mm')" -ForegroundColor Cyan

# Disks
Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
    $used = [math]::Round(100 - ($_.FreeSpace / $_.Size * 100))
    $msg = "Disk $($_.DeviceID) $used% used ($([math]::Round($_.FreeSpace/1GB,1)) GB free)"
    if ($used -ge $DiskWarnPercent) { Warn $msg } else { Ok $msg }
}

# Memory
$os = Get-CimInstance Win32_OperatingSystem
$mem = [math]::Round(100 - ($os.FreePhysicalMemory / $os.TotalVisibleMemorySize * 100))
if ($mem -ge 90) { Warn "Memory $mem% used" } else { Ok "Memory $mem% used" }

# Automatic services that are not running (ignoring trigger-start services that stop by design)
$stopped = Get-CimInstance Win32_Service -Filter "StartMode='Auto' AND State<>'Running'" |
    Where-Object { $_.Name -notmatch '^(gupdate|sppsvc|RemoteRegistry|edgeupdate|MapsBroker|tiledatamodelsvc|CDPSvc|wuauserv)' }
if ($stopped) { Warn "Automatic services not running: $($stopped.Name -join ', ')" } else { Ok "All automatic services running" }

# Pending reboot
$pending = (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending') -or
           (Test-Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired')
if ($pending) { Warn "Reboot pending" } else { Ok "No pending reboot" }

# Time sync
$line = w32tm /query /status 2>$null | Select-String 'Source:' | Select-Object -First 1
$src = if ($line) { $line.ToString() -replace '.*Source:\s*', '' } else { '' }
if (-not $src) { Warn "Could not read time status (is the Windows Time service running?)" }
elseif ($src -match 'Local CMOS Clock|Free-running') { Warn "Time source is '$src' (not synced)" }
else { Ok "Time source: $src" }

# Critical and error events in the last 24 hours
$crit = Get-WinEvent -FilterHashtable @{ LogName = 'System'; Level = 1, 2; StartTime = (Get-Date).AddHours(-24) } -ErrorAction SilentlyContinue
if ($crit) {
    Warn "$($crit.Count) critical/error events in the System log (last 24h). Top sources:"
    $crit | Group-Object ProviderName | Sort-Object Count -Descending | Select-Object -First 5 Count, Name | Format-Table -AutoSize
} else { Ok "No critical/error events in the System log (last 24h)" }

Write-Host "`nResult: $issues issue(s)" -ForegroundColor Cyan
