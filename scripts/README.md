# Scripts

[Back to the main page](../README.md)

These are the lab commands, grouped into files. The commands were run one at a time during the labs. The grouped files have not been run from start to finish, so read each one and take a VM snapshot first.

| File | Run on | Purpose |
|---|---|---|
| [01-setup-auditing-users-firewall.ps1](01-setup-auditing-users-firewall.ps1) | Windows | Auditing, practice users and firewall rules |
| [02-get-logon-events.ps1](02-get-logon-events.ps1) | Windows | Table of 4624 and 4625 events |
| [03-setup-file-auditing.ps1](03-setup-file-auditing.ps1) | Windows | Shared folder and auditing entry |
| [04-show-labfiles.ps1](04-show-labfiles.ps1) | Windows | `Show-LabFiles`: who changed or deleted files |
| [05-setup-rbac.ps1](05-setup-rbac.ps1) | Windows | Groups, folders and permissions |
| [kali-connectivity-tests.sh](kali-connectivity-tests.sh) | Kali | Network checks |
| [kali-logon-tests.sh](kali-logon-tests.sh) | Kali | Failed and successful logons |
| [wazuh-repeated-failures-monitor.json](wazuh-repeated-failures-monitor.json) | Wazuh Dev Tools | Body for `POST _plugins/_alerting/monitors` |
| [wazuh-fim-labdata.xml](wazuh-fim-labdata.xml) | Windows agent | File monitoring line for `ossec.conf` |

After the labs, remove the practice users and the "LAB SMB" and "LAB ping" firewall rules, or go back to the snapshot.
