<#
.SYNOPSIS
  List listening TCP ports and UDP endpoints with the owning process and service.
.EXAMPLE
  .\Get-ListeningPorts.ps1
  .\Get-ListeningPorts.ps1 -Port 3389
#>
param([int]$Port)

$svc = @{}
Get-CimInstance Win32_Service | Where-Object ProcessId -gt 0 | Group-Object ProcessId | ForEach-Object {
    $svc[[int]$_.Name] = ($_.Group.Name -join ', ')
}

$tcp = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue |
    Select-Object @{n='Proto';e={'TCP'}}, LocalAddress, LocalPort, OwningProcess
$udp = Get-NetUDPEndpoint -ErrorAction SilentlyContinue |
    Select-Object @{n='Proto';e={'UDP'}}, LocalAddress, LocalPort, OwningProcess

$all = @($tcp) + @($udp)
if ($Port) { $all = $all | Where-Object LocalPort -eq $Port }

$all | Sort-Object Proto, LocalPort -Unique | Select-Object Proto, LocalAddress, LocalPort,
    @{ n = 'PID';     e = { $_.OwningProcess } },
    @{ n = 'Process'; e = { (Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName } },
    @{ n = 'Service'; e = { $svc[[int]$_.OwningProcess] } } |
    Format-Table -AutoSize
