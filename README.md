# windows-server-powershell

Small **read-only PowerShell scripts for Windows Server admins**: the checks I run first when a server is slow, under attack or restarted unexpectedly. None of them change anything.

| Script | What it answers |
|---|---|
| `Test-ServerHealth.ps1` | Disks, memory, stopped automatic services, pending reboot, time sync, critical events in the last 24h |
| `Get-FailedLogons.ps1` | Who is trying to log in? Event 4625 grouped by source IP and user name (RDP brute force) |
| `Get-RestartHistory.ps1` | When and why did the server restart? Events 1074, 6008, 41 and 1001 in one timeline |
| `Get-ListeningPorts.ps1` | Which ports are open, and which process and service owns each one |

## Use

Open **PowerShell as Administrator**, then:

```powershell
Set-ExecutionPolicy -Scope Process Bypass   # only for this window
.\Test-ServerHealth.ps1
.\Get-FailedLogons.ps1 -Hours 48 -Top 10
.\Get-RestartHistory.ps1 -Days 14
.\Get-ListeningPorts.ps1 -Port 3389
```

Written for Windows Server 2016 and later (Windows PowerShell 5.1).

## Related articles

- [Windows Server Event 4625: Read Failed Logons and Spot RDP Attacks](https://arootinshahbazi.com/en/windows-event-4625-failed-logons/)
- [Why Did Windows Server Restart? Build a Timeline with Event Log and PowerShell](https://arootinshahbazi.com/en/why-did-windows-server-restart-event-log/)
- [Find Open Ports and the Owning Process on Windows With Get-NetTCPConnection](https://arootinshahbazi.com/en/windows-get-nettcpconnection-ports/)
- [Filter Windows Event Logs With Get-WinEvent](https://arootinshahbazi.com/en/windows-get-winevent-filterhashtable/)
- [Windows Server Time Sync with w32tm](https://arootinshahbazi.com/en/windows-time-sync-w32tm/)
- [Windows Service Recovery Options](https://arootinshahbazi.com/en/windows-service-recovery-options/)
- [Repair Windows System Files With DISM and SFC](https://arootinshahbazi.com/en/windows-dism-sfc-repair/)

## License

MIT. Need help with Windows Server? [arootinshahbazi.com/en/services](https://arootinshahbazi.com/en/services/)
