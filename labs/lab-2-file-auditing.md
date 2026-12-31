# Lab 2: File auditing

[Back to the main page](../README.md)

**Objective:** record who changes or deletes a shared file. Windows logs file access only when the audit policy is on and the file or folder has a matching auditing entry [\[7\]](../docs/references.md#ref7).

## Create the folder and permissions

```powershell
New-Item -ItemType Directory -Path C:\LabData\SharedRecords -Force
```

**What it does:** Creates the shared folder used in this lab.

```powershell
Set-Content C:\LabData\SharedRecords\records.txt -Value 'Asha,Present','Ravi,Absent'
```

**What it does:** Creates `records.txt` with two sample attendance lines.

```powershell
icacls C:\LabData\SharedRecords /grant "labuser1:(OI)(CI)M" "labuser2:(OI)(CI)M"
```

**What it does:** Gives both users Modify permission on the folder and everything inside it [\[8\]](../docs/references.md#ref8).

![The folder, file and permissions being created.](../screenshots/lab-2/L2-0-setup-commands.png)

*Figure 11. The folder, file and permissions being created.*

![labuser1 and labuser2 both have Modify on SharedRecords.](../screenshots/lab-2/L2-2-sharedrecords-permissions.png)

*Figure 12. labuser1 and labuser2 both have Modify on SharedRecords.*

## Add the auditing entry

```powershell
$acl = Get-Acl C:\LabData -Audit
$rule = New-Object System.Security.AccessControl.FileSystemAuditRule('Everyone','WriteData,AppendData,Delete,DeleteSubdirectoriesAndFiles','ContainerInherit,ObjectInherit','None','Success,Failure')
$acl.AddAuditRule($rule)
Set-Acl C:\LabData $acl
```

**What it does:** Adds an auditing entry to `C:\LabData` so that any user’s attempt to write or delete inside it is logged, whether it succeeds or fails.

```powershell
(Get-Acl C:\LabData\SharedRecords -Audit).Audit
```

**What it does:** Displays the auditing entry to confirm that the subfolder inherited it.

![The auditing entry as shown in PowerShell.](../screenshots/lab-2/L2-0-setup-commands.png)

*Figure 13. The auditing entry as shown in PowerShell.*

![The same entry on the Auditing tab, inherited from C:\LabData.](../screenshots/lab-2/L2-3-auditing-tab.png)

*Figure 14. The same entry on the Auditing tab, inherited from C:\LabData.*

## Act as two employees

```bat
echo Ravi,Present edited by labuser1 >> C:\LabData\SharedRecords\records.txt
```

**What it does:** Adds one line to the end of the file, run as labuser1.

```bat
type C:\LabData\SharedRecords\records.txt
```

**What it does:** Displays the contents of the file.

![labuser1 changes the file.](../screenshots/lab-2/L2-4-labuser1-edit.png)

*Figure 15. labuser1 changes the file.*

```bat
del C:\LabData\SharedRecords\records.txt
```

**What it does:** Deletes the file, run as labuser2.

![labuser2 deletes the file.](../screenshots/lab-2/L2-5-labuser2-delete.png)

*Figure 16. labuser2 deletes the file.*

## Find out who did it

```powershell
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
```

**What it does:** Defines a reusable command that reads the last three hours of file events, keeps only those inside `LabData`, and lists the time, user, program, access type and file for each.

```powershell
Show-LabFiles
```

**What it does:** Runs that command and prints the file activity table.

![File activity by user. Access 0x6 is a write, and 0x10000 is a delete.](../screenshots/lab-2/L2-9-show-labfiles.png)

*Figure 17. File activity by user. Access 0x6 is a write, and 0x10000 is a delete.*

![Event 4663: labuser1 wrote to records.txt.](../screenshots/lab-2/L2-6-4663-labuser1-write.png)

*Figure 18. Event 4663: labuser1 wrote to records.txt.*

![Event 4660: ayush deleted an object, shown only by its handle, 0x5b8c.](../screenshots/lab-2/L2-8-4660-ayush-folder-delete.png)

*Figure 19. Event 4660: ayush deleted an object, shown only by its handle, 0x5b8c.*

![Event 4659: labuser2 requested a handle to records.txt with intent to delete.](../screenshots/lab-2/L2-7-4659-labuser2-delete.png)

*Figure 20. Event 4659: labuser2 requested a handle to records.txt with intent to delete.*

## Results

**Table 4.** File events on 30 December 2026

| Time | User | Object | Action | Event ID |
|---|---|---|---|---|
| 3:15:01 PM | ayush | records.txt | Written with PowerShell | 4663 |
| 3:16:09 PM | labuser1 | records.txt | Modified | 4663 |
| 3:17:13 PM | labuser2 | records.txt | Deleted | 4659 |
| 3:22:53 PM | ayush | records.txt | Written with PowerShell | 4663 |
| 3:23:35 PM | labuser1 | records.txt | Modified | 4663 |
| 3:24:22 PM | labuser2 | records.txt | Deleted | 4659 |
| 3:25:13 PM | ayush | SharedRecords folder | Deleted in File Explorer | 4663, 4660 |
| 3:25:13 PM | ayush | LabData folder | Delete access used in File Explorer | 4663 (twice) |
| 3:27:39 PM | labuser1 | records.txt | Modified | 4663 |
| 3:28:35 PM | labuser2 | records.txt | Deleted | 4659 |

**Finding: the event ID depended on how the item was deleted.** The `del` command was logged as 4659, while File Explorer produced 4663 and 4660. A search for only 4663 and 4660 would have missed labuser2 completely. Event 4660 also has no object name, so it must be matched to a 4663 event by handle ID [\[9\]](../docs/references.md#ref9) [\[10\]](../docs/references.md#ref10). Microsoft lists 4659 as “a handle to an object was requested with intent to delete” [\[11\]](../docs/references.md#ref11).

**Accountability and integrity.** Both users had the same Modify permission, so permissions alone could not show who changed or removed the record. The audit log linked each action to a named account and an exact time. This supports accountability, because a user cannot easily deny the action. It also supports integrity, because an unauthorised change can be noticed and investigated. Auditing does not prevent the change or restore the file, so backups are still needed.
