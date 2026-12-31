# Labs 2 and 3: lists who wrote, deleted or was refused access to files in LabData.
# Run on the Windows lab VM in an administrator PowerShell window.
# Load it with:  . .\scripts\04-show-labfiles.ps1
# Then run:      Show-LabFiles   or   Show-LabFiles -Last 10

function Show-LabFiles {
  param([int]$Last = 1000)
  $seen = @{}
  Get-WinEvent -Oldest -FilterHashtable @{LogName='Security'; Id=4656,4659,4660,4663; StartTime=(Get-Date).AddHours(-3)} |
    ForEach-Object {
      $d = @{}
      ([xml]$_.ToXml()).Event.EventData.Data | ForEach-Object { $d[$_.Name] = $_.'#text' }
      $key  = "$($d.ProcessId)/$($d.HandleId)"
      $file = $d.ObjectName
      if ($_.Id -eq 4663) { $seen[$key] = $file }
      if ($_.Id -eq 4660) { $file = $seen[$key] }
      if ($file -like '*\LabData*') {
        [pscustomobject]@{
          Time = $_.TimeCreated; Id = $_.Id; Result = ($_.KeywordsDisplayNames -join ',')
          User = $d.SubjectUserName; Process = ($d.ProcessName -split '\\')[-1]
          Access = $d.AccessMask; Handle = $d.HandleId; File = $file
        }
      }
    } | Select-Object -Last $Last | Format-Table -AutoSize
}
