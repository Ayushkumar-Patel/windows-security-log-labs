# Lab environment and setup

[Back to the main page](../README.md)

**Table 2.** Virtual machines

| VM | Role | Operating system | IP address |
|---|---|---|---|
| Wazuh | SIEM server, indexer and dashboard (agent 001) | Amazon Linux 2023 | 192.168.152.141 |
| Ubuntu | Victim endpoint (agent 002, ubuntu-victim) | Ubuntu 24.04.1 LTS | 192.168.152.139 |
| Windows | Victim endpoint (agent 003, windows-victim) | Windows 11 Home | 192.168.152.140 |
| Kali | Attacker | Kali Linux | 192.168.152.133 |
| Parrot | Attacker (not used in these tests) | Parrot OS | 192.168.152.144 |

Windows 11 Home cannot act as a Remote Desktop host [\[2\]](../docs/references.md#ref2), so the remote logon tests used file sharing (SMB) from Kali instead. Audit settings were changed with `auditpol` in place of the Local Security Policy console. Some screenshots are cropped so that the text stays readable.

## Turn on auditing

These commands ran in an administrator PowerShell window on Windows [\[3\]](../docs/references.md#ref3).

```powershell
auditpol /set /subcategory:"Logon" /success:enable /failure:enable
```

**What it does:** Tells Windows to record both successful and failed logons in the Security log.

```powershell
auditpol /set /subcategory:"File System" /success:enable /failure:enable
```

**What it does:** Tells Windows to record successful and failed access to files and folders that have an auditing entry.

```powershell
auditpol /get /subcategory:"File System"
```

**What it does:** Displays the current audit setting so that it can be checked.

![File System auditing is set to Success and Failure.](../screenshots/lab-2/L2-1-audit-policy.png)

*Figure 1. File System auditing is set to Success and Failure.*

## Create the practice users

```powershell
$pw = Read-Host "Lab password" -AsSecureString
foreach ($u in 'labuser1','labuser2','exec1','mgr1','peer1','peer2') {
  New-LocalUser -Name $u -Password $pw
  Add-LocalGroupMember -Group 'Users' -Member $u
}
```

**What it does:** Asks for one lab password without showing it, then creates six local users and adds each one to the standard Users group.

```powershell
Get-LocalUser
```

**What it does:** Lists the local accounts and shows whether each one is enabled.

![The six practice accounts and the main account, ayush, are enabled.](../screenshots/setup/S-1-local-users.png)

*Figure 2. The six practice accounts and the main account, ayush, are enabled.*
