# Lab 1: lists the last hour of successful (4624) and failed (4625) logons.
# Run on the Windows lab VM in an administrator PowerShell window.

Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4624,4625; StartTime=(Get-Date).AddHours(-1)} |
  ForEach-Object {
    $d = @{}
    ([xml]$_.ToXml()).Event.EventData.Data | ForEach-Object { $d[$_.Name] = $_.'#text' }
    [pscustomobject]@{
      Time = $_.TimeCreated; Id = $_.Id; Account = $d.TargetUserName
      Type = $d.LogonType; SourceIP = $d.IpAddress; SubStatus = $d.SubStatus
    }
  } | Where-Object { $_.Type -in '2','3','7','11' } | Format-Table -AutoSize
