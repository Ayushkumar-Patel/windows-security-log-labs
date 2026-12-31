# Lab 1: Windows logon events

[Back to the main page](../README.md)

**Objective:** identify successful logons (event 4624) and failed logons (event 4625), and read the account, logon type and source address of each [\[4\]](../docs/references.md#ref4) [\[5\]](../docs/references.md#ref5).

## Local logons

```powershell
runas /user:labuser1 cmd
```

**What it does:** Opens a command window as labuser1 after asking for that user’s password, which creates an interactive logon event.

The command was run three times with a wrong password and once with the correct one.

![Three failed runas attempts, followed by one that succeeded.](../screenshots/lab-1/L1-1a-runas-failures.png)

*Figure 3. Three failed `runas` attempts, followed by one that succeeded.*

![The command window running as labuser1 after the correct password.](../screenshots/lab-1/L1-1b-runas-success-window.png)

*Figure 4. The command window running as labuser1 after the correct password.*

## Remote logons from Kali

```powershell
New-NetFirewallRule -DisplayName "LAB SMB" -Direction Inbound -Protocol TCP -LocalPort 445 -RemoteAddress 192.168.152.133,192.168.152.144 -Action Allow
```

**What it does:** Opens the Windows file-sharing port (TCP 445) to the two attacker VMs only.

![The LAB SMB firewall rule was created and enabled.](../screenshots/lab-1/L1-0-smb-firewall-rule.png)

*Figure 5. The LAB SMB firewall rule was created and enabled.*

The next three commands ran on Kali [\[6\]](../docs/references.md#ref6).

```bash
smbclient '//192.168.152.140/IPC$' -U 'labuser1%WrongPass1' -c exit
```

**What it does:** Tries to log on to Windows over the network as a real user with a wrong password.

```bash
smbclient '//192.168.152.140/IPC$' -U 'nosuchuser%WrongPass1' -c exit
```

**What it does:** Tries to log on to Windows with a user name that does not exist.

```bash
smbclient '//192.168.152.140/IPC$' -U labuser1 -c exit
```

**What it does:** Prompts for the password, logs on as labuser1 and disconnects straight away.

![Two failed network logons and one successful logon from Kali.](../screenshots/lab-1/L1-2-kali-smbclient.png)

*Figure 6. Two failed network logons and one successful logon from Kali.*

## Reading the events

```bat
eventvwr.msc
```

**What it does:** Opens Event Viewer, where the Security log can be filtered by event ID.

![The Security log filtered to 4625, with the nosuchuser event selected. Sub status 0xC0000064 means the account does not exist.](../screenshots/lab-1/L1-3-4625-list-and-nosuchuser.png)

*Figure 7. The Security log filtered to 4625, with the nosuchuser event selected. Sub status 0xC0000064 means the account does not exist.*

![Failed logon (4625) for labuser1 from Kali. Sub status 0xC000006A means a wrong password.](../screenshots/lab-1/L1-4-4625-labuser1-from-kali.png)

*Figure 8. Failed logon (4625) for labuser1 from Kali. Sub status 0xC000006A means a wrong password.*

![Successful logon (4624) for labuser1 from Kali, with logon type 3.](../screenshots/lab-1/L1-5-4624-labuser1-from-kali.png)

*Figure 9. Successful logon (4624) for labuser1 from Kali, with logon type 3.*

```powershell
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4624,4625; StartTime=(Get-Date).AddHours(-1)} |
  ForEach-Object {
    $d = @{}
    ([xml]$_.ToXml()).Event.EventData.Data | ForEach-Object { $d[$_.Name] = $_.'#text' }
    [pscustomobject]@{
      Time = $_.TimeCreated; Id = $_.Id; Account = $d.TargetUserName
      Type = $d.LogonType; SourceIP = $d.IpAddress; SubStatus = $d.SubStatus
    }
  } | Where-Object { $_.Type -in '2','3','7','11' } | Format-Table -AutoSize
```

**What it does:** Reads the last hour of logon events, extracts the useful fields from each one, hides service logons and prints the rest as a table.

![All seven logon events in one table.](../screenshots/lab-1/L1-6-powershell-table.png)

*Figure 10. All seven logon events in one table.*

## Results

**Table 3.** Logon events on 30 December 2026

| Time | Event ID | Result | Account | Logon type | Source IP | Reason |
|---|---|---|---|---|---|---|
| 2:50:50 PM | 4625 | Failed | labuser1 | 2 (interactive) | ::1 (local) | Wrong password |
| 2:50:56 PM | 4625 | Failed | labuser1 | 2 (interactive) | ::1 (local) | Wrong password |
| 2:51:01 PM | 4625 | Failed | labuser1 | 2 (interactive) | ::1 (local) | Wrong password |
| 2:51:07 PM | 4624 | Success | labuser1 | 2 (interactive) | ::1 (local) | – |
| 2:54:39 PM | 4625 | Failed | labuser1 | 3 (network) | 192.168.152.133 | Wrong password |
| 2:54:59 PM | 4625 | Failed | nosuchuser | 3 (network) | 192.168.152.133 | No such user |
| 2:55:30 PM | 4624 | Success | labuser1 | 3 (network) | 192.168.152.133 | – |

**Spotting brute force.** A brute-force attack shows up as many 4625 events in a short time, usually from one source address. Regular timing suggests a tool: the log also holds ten failures from 27 December, spaced exactly two seconds apart, while the manual attempts in each set were 5 to 20 seconds apart. Many different account names suggest that the attacker is guessing users as well as passwords. The most urgent sign is a 4624 from the same address right after the failures, because the attacker may have found the password.
