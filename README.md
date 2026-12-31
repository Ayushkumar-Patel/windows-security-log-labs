# Windows Security Log Labs

Hands-on Windows security labs: logon events (4624/4625), file auditing, RBAC and Wazuh 5 SIEM monitoring in a virtual lab, with PowerShell scripts, event data and screenshots.

All tests ran on 30 December 2026 in a private virtual lab, against my own machines.

## Labs and results

| Lab | Result |
|---|---|
| [1. Logon events](labs/lab-1-logon-events.md) | Five wrong passwords produced five failed-logon events (4625). Each event showed the account, the logon type and the source address. |
| [2. File auditing](labs/lab-2-file-auditing.md) | The Security log named labuser1 as the user who edited the file and labuser2 as the user who deleted it. |
| [3. RBAC](labs/lab-3-rbac.md) | The read-only user was blocked from editing. The log told apart two users who had identical rights. |
| [4. Wazuh](labs/lab-4-wazuh-monitoring.md) | A burst of low-level logon failures was turned into one High alert, and file monitoring showed the exact text that changed. |
| [5. Connectivity](labs/lab-5-vm-connectivity.md) | The tested virtual machines reached each other with 0% packet loss, and all three Wazuh agents were active. |

Start with the [lab environment and setup](labs/00-lab-environment.md). Lab 5 was completed first, to confirm that the VMs could reach each other.

## Lab network

```mermaid
flowchart LR
  K["Kali (attacker)<br>192.168.152.133"] -->|SMB logons| W["Windows 11 Home (victim)<br>192.168.152.140"]
  K -->|SSH logons| U["Ubuntu 24.04 (victim)<br>192.168.152.139"]
  W -->|agent 003| S["Wazuh 5.0.0 server<br>192.168.152.141"]
  U -->|agent 002| S
```

A Parrot OS VM (192.168.152.144) was also available but was not used in these tests.

## Event IDs used

| Event ID | Meaning | Seen in |
|---|---|---|
| 4624 | Successful logon | Lab 1 |
| 4625 | Failed logon | Labs 1 and 4 |
| 4656 | Handle to an object requested (failure means access was refused) | Lab 3 |
| 4659 | Handle requested with intent to delete (the `del` command) | Lab 2 |
| 4660 | Object deleted | Lab 2 |
| 4663 | Object accessed, such as a write or delete | Labs 2 and 3 |

## What I learned

The labs showed how prevention and detection work together. RBAC stopped a user who should not have been able to edit a file. Auditing identified the person behind a change when several users had the same rights. Wazuh brought events from several machines together, raised an alert on a pattern that single events did not reveal, and showed the exact content of a file change.

Three practical lessons stand out:

- Test audit settings before relying on them. The denied edit was not logged until Handle Manipulation auditing was turned on.
- Search for more than one event ID. A deletion can appear as 4659, or as 4663 with 4660.
- Look at patterns as well as levels. Ten “low” findings together were a simulated brute-force attack.

## Folders

| Folder | Contents |
|---|---|
| [labs](labs) | Step-by-step write-up of each lab |
| [scripts](scripts/README.md) | PowerShell, Bash and Wazuh files |
| [data](data/README.md) | Event tables as CSV files |
| [screenshots](screenshots) | Evidence, grouped by lab |
| [homework](homework/part-3-homework.md) | Part 3 homework answers |
| [reports](reports) | Full lab report in Word format |
| [docs](docs/references.md) | References |

## Safety

Run these commands only on machines that you own or have permission to test. The IP addresses are private lab addresses, and the passwords shown in the commands are deliberate wrong guesses.
