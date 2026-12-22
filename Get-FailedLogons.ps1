<#
.SYNOPSIS
  Summarise failed logons (Event ID 4625) to spot RDP brute-force attempts.
.EXAMPLE
  .\Get-FailedLogons.ps1 -Hours 24 -Top 15
.NOTES
  Read-only. Run in an elevated PowerShell (needs access to the Security log).
#>
param(
    [int]$Hours = 24,
    [int]$Top = 20
)

$since = (Get-Date).AddHours(-$Hours)
try {
    $events = Get-WinEvent -FilterHashtable @{ LogName = 'Security'; Id = 4625; StartTime = $since } -ErrorAction Stop
} catch {
    Write-Host "No failed logons in the last $Hours hours (or no access to the Security log)." -ForegroundColor Green
    return
}

$rows = foreach ($e in $events) {
    $x = [xml]$e.ToXml()
    $d = @{}
    foreach ($n in $x.Event.EventData.Data) { $d[$n.Name] = $n.'#text' }
    [pscustomobject]@{
        Time      = $e.TimeCreated
        User      = $d['TargetUserName']
        SourceIP  = $d['IpAddress']
        LogonType = $d['LogonType']   # 3 = network, 10 = RDP
        Status    = $d['SubStatus']   # 0xC000006A = bad password, 0xC0000064 = unknown user
    }
}

Write-Host "`nFailed logons in the last $Hours hours: $($rows.Count)" -ForegroundColor Yellow

Write-Host "`nTop source IPs:" -ForegroundColor Cyan
$rows | Group-Object SourceIP | Sort-Object Count -Descending | Select-Object -First $Top Count, Name | Format-Table -AutoSize

Write-Host "Top targeted user names:" -ForegroundColor Cyan
$rows | Group-Object User | Sort-Object Count -Descending | Select-Object -First $Top Count, Name | Format-Table -AutoSize
