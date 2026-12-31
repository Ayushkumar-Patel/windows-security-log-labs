# Lab 4: Wazuh monitoring

[Back to the main page](../README.md)

**Objective:** review security findings in Wazuh and decide which to investigate first. The lab runs Wazuh 5.0.0, which calls a detection a “finding” and uses level words, from informational to critical, instead of the numeric rule levels in the handout [\[13\]](../docs/references.md#ref13).

## Generate logon activity

```bash
ssh wronguser@192.168.152.139
```

**What it does:** Tries to log on to the Ubuntu VM with a user that does not exist, using three wrong passwords.

```bash
ssh ubuntu@192.168.152.139
```

**What it does:** Logs on to the Ubuntu VM as a real user, first with three wrong passwords and then with the correct one.

![Failed and successful SSH logons from Kali.](../screenshots/lab-4/L4-2-kali-ssh-attempts.png)

*Figure 30. Failed and successful SSH logons from Kali.*

```bash
for i in $(seq 1 10); do smbclient '//192.168.152.140/IPC$' -U 'nosuchuser%wrong' -c exit; done
```

**What it does:** Repeats a failed Windows logon ten times in a row to imitate a brute-force attack.

![Ten failed logons sent to Windows from Kali.](../screenshots/lab-4/L4-2b-kali-smb-burst.png)

*Figure 31. Ten failed logons sent to Windows from Kali.*

## Review the findings

In Threat Hunting, the Findings tab was filtered to each victim. Every failed logon appeared as a separate finding with the level “low”.

```text
event.action: authentication-failure
```

**What it does:** Used in the dashboard search bar, this filter shows only failed logons [\[14\]](../docs/references.md#ref14).

![Findings on ubuntu-victim.](../screenshots/lab-4/L4-3-ubuntu-findings.png)

*Figure 32. Findings on ubuntu-victim.*

![One SSH failure opened, showing the user (ubuntu) and the source address of Kali.](../screenshots/lab-4/L4-4-ssh-failed-password.png)

*Figure 33. One SSH failure opened, showing the user (ubuntu) and the source address of Kali.*

![Findings on windows-victim: ten logon failures, and one high finding for an audit policy change.](../screenshots/lab-4/L4-5-windows-findings.png)

*Figure 34. Findings on windows-victim: ten logon failures, and one high finding for an audit policy change.*

## Turn the burst into one alert

Wazuh 5.0 judges each event on its own and has no built-in rule that counts repeated failures, so a monitor was added to do the counting [\[13\]](../docs/references.md#ref13) [\[14\]](../docs/references.md#ref14).

```json
POST _plugins/_alerting/monitors
{
  "type": "monitor",
  "monitor_type": "bucket_level_monitor",
  "name": "Repeated authentication failures",
  "enabled": true,
  "schedule": { "period": { "interval": 1, "unit": "MINUTES" } },
  "inputs": [{
    "search": {
      "indices": ["wazuh-findings-v5-*"],
      "query": {
        "size": 0,
        "query": { "bool": { "filter": [
          { "term": { "event.action": "authentication-failure" } },
          { "range": { "@timestamp": {
            "gte": "{{period_end}}||-5m",
            "lte": "{{period_end}}",
            "format": "epoch_millis"
          } } }
        ] } },
        "aggregations": { "by_source": { "composite": { "sources": [
          { "agent": { "terms": { "field": "wazuh.agent.name" } } },
          { "source_ip": { "terms": { "field": "source.ip" } } }
        ] } } }
      }
    }
  }],
  "triggers": [{
    "bucket_level_trigger": {
      "name": "8 or more failures from one address in 5 minutes",
      "severity": "2",
      "condition": {
        "buckets_path": { "failures": "_count" },
        "parent_bucket_path": "by_source",
        "script": { "source": "params.failures >= 8", "lang": "painless" }
      },
      "actions": []
    }
  }]
}
```

**What it does:** Run in the dashboard’s Dev Tools, this creates a check that runs every minute and raises a High alert when one address causes 8 or more failed logons on the same agent within 5 minutes.

![The monitor raised a High alert at 4:44 PM. The panel header shows the time as 3:44 pm CST; this report uses the time in the alert row, which matches the other events.](../screenshots/lab-4/L4-6-brute-force-alert.png)

*Figure 35. The monitor raised a High alert at 4:44 PM. The panel header shows the time as 3:44 pm CST; this report uses the time in the alert row, which matches the other events.*

## Monitor file changes

The default Wazuh agent configuration on Windows leaves out events 4656, 4660 and 4663 [\[15\]](../docs/references.md#ref15), so Wazuh’s own file integrity monitoring was used instead.

```bat
notepad "C:\Program Files (x86)\ossec-agent\ossec.conf"
```

**What it does:** Opens the Wazuh agent’s configuration file for editing.

```xml
<directories check_all="yes" whodata="yes" report_changes="yes">C:\LabData</directories>
```

**What it does:** Tells the agent to watch `C:\LabData` and to record both who changed a file and which text changed [\[16\]](../docs/references.md#ref16) [\[17\]](../docs/references.md#ref17).

![The new line inside the syscheck section of ossec.conf.](../screenshots/lab-4/L4-7-ossec-conf-labdata.png)

*Figure 36. The new line inside the syscheck section of ossec.conf.*

```powershell
Restart-Service -Name WazuhSvc
```

**What it does:** Restarts the Wazuh agent so that it loads the new setting.

```bat
echo Ravi,late > C:\LabData\Peers\attendance.txt
```

**What it does:** Changes the attendance record again, run as peer2.

![peer2 changes the record.](../screenshots/lab-4/L4-8a-peer2-edit.png)

*Figure 37. peer2 changes the record.*

![Wazuh reports the modified file as a medium finding.](../screenshots/lab-4/L4-8b-fim-finding-list.png)

*Figure 38. Wazuh reports the modified file as a medium finding.*

![The opened finding names peer2 and cmd.exe.](../screenshots/lab-4/L4-8c-fim-finding-user.png)

*Figure 39. The opened finding names peer2 and cmd.exe.*

The finding’s JSON record also held the changed text in the `file.diff` field:

```diff
< Ravi,Present
---
> Ravi,late
```

## Results

**Table 7.** Selected Wazuh findings on 30 December 2026

| Time | Agent | Finding | Level | Source IP |
|---|---|---|---|---|
| 4:20:18 PM | windows-victim | Audit or logging policy changed - ayush | high | Local |
| 4:28:19 PM | ubuntu-victim | Failed authentication attempt - wronguser | low | 192.168.152.133 |
| 4:28:49 PM | ubuntu-victim | Failed authentication attempt - ubuntu | low | 192.168.152.133 |
| 4:28:59 PM | ubuntu-victim | Successful user authentication - ubuntu | informational | 192.168.152.133 |
| 4:29:40 to 4:30:00 PM | windows-victim | Logon failed - nosuchuser (10 findings) | low | 192.168.152.133 |
| 4:48:28 PM | windows-victim | File modified - attendance.txt | medium | Local |

**Order of investigation**

1. **Audit policy change (high).** Attackers can change audit settings to hide their activity. Microsoft also rates a system audit policy change as high [\[11\]](../docs/references.md#ref11). Here, it was the planned `auditpol` command.
2. **Successful logon after failures (informational).** The ubuntu account logged on seconds after several failures from the same address, so the password may have been guessed. Its low level makes it easy to miss.
3. **Repeated logon failures (low, raised to High by the monitor).** The number and speed of the failures match brute force, MITRE ATT&CK technique T1110 [\[18\]](../docs/references.md#ref18).
4. **File modification (medium).** The change to an attendance record matches stored data manipulation, technique T1565.001 [\[19\]](../docs/references.md#ref19), and should be checked with the file’s owner.

The handout’s advice is to start with high and critical events, then medium, then low. This lab supports that advice but shows its limit: context, such as a success right after failures, can matter more than the level of a single event.
