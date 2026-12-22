<#
.SYNOPSIS
  Show when and why a Windows Server restarted: planned restarts, crashes and unexpected shutdowns.
.EXAMPLE
  .\Get-RestartHistory.ps1 -Days 30
.NOTES
  Read-only. Event IDs: 1074 = restart/shutdown requested (who and why), 6008 = unexpected shutdown,
  41 = Kernel-Power (lost power or hard reset), 1001 = BugCheck (blue screen), 6005/6006 = event log start/stop.
#>
param([int]$Days = 30)

$since = (Get-Date).AddDays(-$Days)
$filter = @{ LogName = 'System'; Id = 1074, 6008, 41, 1001, 6005, 6006; StartTime = $since }

Get-WinEvent -FilterHashtable $filter -ErrorAction SilentlyContinue |
    Sort-Object TimeCreated |
    Select-Object TimeCreated, Id,
        @{ n = 'Type'; e = {
            switch ($_.Id) {
                1074 { 'Requested restart/shutdown' }
                6008 { 'UNEXPECTED shutdown' }
                41   { 'Kernel-Power (power loss / hard reset)' }
                1001 { 'BugCheck (blue screen)' }
                6005 { 'Boot (event log started)' }
                6006 { 'Clean shutdown (event log stopped)' }
            } } },
        @{ n = 'Detail'; e = { ($_.Message -split "`n")[0].Trim() } } |
    Format-Table -AutoSize -Wrap

$boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
Write-Host "Last boot: $boot  (uptime $([int]((Get-Date) - $boot).TotalHours) hours)" -ForegroundColor Cyan
