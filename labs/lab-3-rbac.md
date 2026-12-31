# Lab 3: Role-based access control

[Back to the main page](../README.md)

**Objective:** compare a hierarchy, where permissions limit what each role can do, with a team of equals, where only the log shows who made a change.

**Table 5.** Users, roles and permissions

| User | Role | Folder | Permission |
|---|---|---|---|
| exec1 | Executives group | Hierarchy | Read |
| mgr1 | Managers group | Hierarchy | Modify |
| peer1 and peer2 | Equal peers | Peers | Modify |

## Create groups and folders

```powershell
New-LocalGroup -Name Executives
New-LocalGroup -Name Managers
```

**What it does:** Creates one local group for each role.

```powershell
Add-LocalGroupMember -Group Executives -Member exec1
Add-LocalGroupMember -Group Managers -Member mgr1
```

**What it does:** Places each user in the group that matches the role.

```powershell
Get-LocalGroupMember Executives
Get-LocalGroupMember Managers
```

**What it does:** Lists the members of each group.

![exec1 is in Executives and mgr1 is in Managers.](../screenshots/lab-3/L3-1-group-members.png)

*Figure 21. exec1 is in Executives and mgr1 is in Managers.*

```powershell
New-Item -ItemType Directory -Path C:\LabData\Hierarchy, C:\LabData\Peers -Force
```

**What it does:** Creates the two folders used in this lab.

```powershell
Set-Content C:\LabData\Hierarchy\report.txt -Value 'Quarterly report v1'
Set-Content C:\LabData\Peers\attendance.txt -Value 'Ravi,Unmarked'
```

**What it does:** Creates one sample file in each folder.

```powershell
icacls C:\LabData\Hierarchy /inheritance:r /grant "Executives:(OI)(CI)R" "Managers:(OI)(CI)M" "Administrators:(OI)(CI)F" "SYSTEM:(OI)(CI)F"
```

**What it does:** Removes the inherited permissions, then gives Executives Read, Managers Modify, and administrators and the system Full control.

```powershell
icacls C:\LabData\Peers /inheritance:r /grant "peer1:(OI)(CI)M" "peer2:(OI)(CI)M" "Administrators:(OI)(CI)F" "SYSTEM:(OI)(CI)F"
```

**What it does:** Removes the inherited permissions, then gives both peers the same Modify permission.

```powershell
icacls C:\LabData\Hierarchy
icacls C:\LabData\Peers
```

**What it does:** Displays the final permissions on each folder.

![Final permissions: R is Read, M is Modify and F is Full control.](../screenshots/lab-3/L3-2-icacls-permissions.png)

*Figure 22. Final permissions: R is Read, M is Modify and F is Full control.*

```powershell
auditpol /set /subcategory:"Handle Manipulation" /success:enable /failure:enable
```

**What it does:** Turns on an extra audit setting, which was needed on this VM before Windows logged the denied edit.

## Test the hierarchy

```bat
type C:\LabData\Hierarchy\report.txt
```

**What it does:** Reads the report, run as exec1.

```bat
echo Edit by exec1 >> C:\LabData\Hierarchy\report.txt
```

**What it does:** Tries to add a line to the report as exec1, which Windows should refuse.

![exec1 can read the report but gets “Access is denied” when editing.](../screenshots/lab-3/L3-3-exec1-access-denied.png)

*Figure 23. exec1 can read the report but gets “Access is denied” when editing.*

```bat
echo Approved by mgr1 >> C:\LabData\Hierarchy\report.txt
```

**What it does:** Adds a line to the report, run as mgr1.

![The edit by mgr1 is accepted.](../screenshots/lab-3/L3-4-mgr1-edit.png)

*Figure 24. The edit by mgr1 is accepted.*

## Test the equal peers

```bat
echo Ravi,Absent > C:\LabData\Peers\attendance.txt
```

**What it does:** Replaces the file contents with “Ravi,Absent”, run as peer1.

![peer1 marks Ravi absent.](../screenshots/lab-3/L3-5-peer1-absent.png)

*Figure 25. peer1 marks Ravi absent.*

```bat
echo Ravi,Present > C:\LabData\Peers\attendance.txt
```

**What it does:** Replaces the file contents with “Ravi,Present”, run as peer2.

![peer2 changes the record to present.](../screenshots/lab-3/L3-6-peer2-present.png)

*Figure 26. peer2 changes the record to present.*

## Investigate

```powershell
Show-LabFiles -Last 10
```

**What it does:** Shows only the ten newest file events from the Lab 2 script.

![The log separates mgr1, peer1 and peer2, and records two denied requests by exec1.](../screenshots/lab-3/L3-7b-show-labfiles-with-exec1-failure.png)

*Figure 27. The log separates mgr1, peer1 and peer2, and records two denied requests by exec1.*

![Event 4663: peer2 wrote to attendance.txt at 4:15:54 PM.](../screenshots/lab-3/L3-8-4663-peer2-write.png)

*Figure 28. Event 4663: peer2 wrote to attendance.txt at 4:15:54 PM.*

![Event 4656, Audit Failure: under Access Reasons, WriteData and AppendData are “Not granted” to exec1.](../screenshots/lab-3/L3-9-4656-exec1-denied.png)

*Figure 29. Event 4656, Audit Failure: under Access Reasons, WriteData and AppendData are “Not granted” to exec1.*

## Results

**Table 6.** RBAC events on 30 December 2026

| Time | User | File | Result | Event ID |
|---|---|---|---|---|
| 4:14:12 PM | mgr1 | report.txt | Edited (allowed) | 4663 |
| 4:15:05 PM | peer1 | attendance.txt | Edited (allowed) | 4663 |
| 4:15:54 PM | peer2 | attendance.txt | Edited (allowed) | 4663 |
| 4:21:37 PM | exec1 | report.txt | Denied | 4656 (failure) [\[12\]](../docs/references.md#ref12) |

**Hierarchy compared with equal peers.** In the hierarchy, RBAC prevented the problem: exec1 could read the report, but the edit was refused. The denied request was also logged, which can reveal a user testing the limits of their access. Among equal peers, RBAC could not help, because peer1 and peer2 both needed Modify permission. The change from “Absent” to “Present” was technically allowed even though it may not have been legitimate. Only the audit log showed that peer2 made the last change. RBAC therefore limits who can act, and logs show who did act, so an organisation needs both.

The Windows log has one limit: it shows that a user wrote to a file, but not what was written. File monitoring in Lab 4 fills this gap.
