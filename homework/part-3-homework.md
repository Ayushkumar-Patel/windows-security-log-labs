# Part 3: Homework

[Back to the main page](../README.md)

This section answers the six Part 3 assignments in the course handout [\[1\]](../docs/references.md#ref1), using the lab results above as evidence where they apply.

## Assignment C18-HW-20261229-01: Conceptual questions

**1. What do Windows Security Event IDs 4624 and 4625 represent?**

Event 4624 means an account logged on successfully [\[4\]](../docs/references.md#ref4). Event 4625 means a logon attempt failed [\[5\]](../docs/references.md#ref5). Both record the account, the time, the logon type and, for network logons, the source address. In Lab 1, five wrong passwords produced five 4625 events, and each correct password produced a 4624.

**2. What is file accounting on a Windows server, and what information does it record when a file is modified, updated or deleted?**

File accounting, which Windows calls object access auditing, logs what users do to chosen files and folders. It needs both an audit policy and an auditing entry on the folder [\[7\]](../docs/references.md#ref7). Each event records the user account, the time, the file or folder, the program used and the type of access, such as write or delete. It does not record the text that changed. In Lab 2, the log showed labuser1 writing to records.txt and labuser2 deleting it.

**3. Why did the instructor say file accounting is related to insider threats rather than DLP?**

Data loss prevention (DLP) aims to stop sensitive data from leaving the organisation. File accounting answers a different question: which authorised person changed or deleted a file inside the organisation? An insider already has permission, so nothing is blocked and no data needs to leave. The log is what links the action to a person.

**4. What is role-based access control (RBAC)? Give an example of different rights for different roles.**

RBAC gives permissions to roles instead of to each person, so a user’s rights depend on their job [\[20\]](../docs/references.md#ref20). In Lab 3, the Executives group had Read permission on a report and the Managers group had Modify. The executive could open the file but got “Access is denied” when editing, while the manager could edit it.

**5. Why is RBAC less effective for accountability when team members work horizontally at the same level, and what helps in that case?**

People at the same level usually need the same rights, so RBAC allows all of them to make the same change. Permissions then cannot show who made it. Audit logs help, provided that each person uses their own account. In Lab 3, peer1 and peer2 had identical rights, but event 4663 showed that peer2 made the last change at 4:15:54 PM.

**6. What is the purpose of Privileged Access Management (PAM) tools?**

PAM tools protect and monitor accounts with high privileges, such as administrators. They help to prevent unauthorised privileged access, give access only when it is needed, monitor privileged sessions and keep records for audits [\[21\]](../docs/references.md#ref21).

**7. Why should organisational policies ensure that administrators and senior leaders are also monitored?**

Administrators can change files, permissions and even audit settings, so their misuse can cause the most damage and be the easiest to hide. Senior leaders may also have wide access or influence. A policy that covers everyone, including the CEO, removes exceptions and gives the security team authority to review these accounts. Control then does not rest with one person.

**8. How should an analyst prioritise event IDs using the criticality shown in an event ID reference table?**

Start with high or critical events, continue with medium, and then review low. Microsoft’s table says that a single high event should be investigated, while medium and low events matter when they are unexpected or far above the normal number [\[11\]](../docs/references.md#ref11). Context can raise a priority: one 4625 is routine, but ten in 20 seconds, as in Lab 4, deserve quick attention.

## Assignment C18-HW-20261229-02: Scenario analysis

**1. An employee with access to HR records deletes a record that reflects badly on them. How can the organisation find out who deleted it?**

**Issue:** this is an insider threat, because an authorised user is misusing their access [\[22\]](../docs/references.md#ref22). It also damages integrity and availability, because the record is gone.

**Detection and investigation:** file auditing must already be on for the HR folder. The analyst searches the Security log for the file name and for events 4663, 4660 and 4659, then notes the account, time and program. Lab 2 showed why all three IDs matter: a command-line delete appeared only as 4659. Next, the analyst uses logon events (4624) to find the computer or source address used, and checks who was at the keyboard, since the account could have been stolen. The record is restored from backup and the logs are kept as evidence. To prevent a repeat, staff should not have delete rights over their own HR records.

**2. Two authorised staff members manage a shared attendance file. One of them, marked absent, changes their status to present. Explain why this is an integrity issue and how logs help.**

**Issue:** integrity means that data has not been changed in an unauthorised way [\[23\]](../docs/references.md#ref23). The staff member may edit the file, but not to falsify their own attendance, so the record can no longer be trusted.

**How logs help:** RBAC does not block the change, because both people have the same rights. Lab 3 reproduced this case: peer1 wrote “Absent”, peer2 changed it to “Present”, and event 4663 named peer2 and the time. Windows does not record the changed text, so Wazuh file monitoring was used in Lab 4 to show the old and new values. The organisation can compare this evidence with door records or a supervisor’s notes. A better process would require someone else to approve changes to a person’s own record.

**3. A finance ledger is changed without authorisation. What log details would you look for to identify the person responsible?**

**Issue:** this is a loss of integrity and possible financial fraud.

**Details to collect:** the account name and logon ID, the exact time, the file path, the access type (write or delete), and the program used, all from event 4663 [\[10\]](../docs/references.md#ref10). The logon ID can be matched to a 4624 event, which gives the logon type and source address. File monitoring can add the exact text that changed. If the ledger is in a finance application, its own transaction log is also needed. The analyst then builds a timeline and checks for failed logons beforehand, access outside working hours and changes to audit settings. An account name shows which account was used, not always which person, so the source computer and other evidence must agree before anyone is accused.

**4. A server administrator misuses full permissions to benefit others (embezzlement), and no alert is raised. What controls, tools and review processes should be in place?**

**Issue:** this is privileged account misuse. No alert appears because the administrator’s actions are technically allowed.

**Controls:** a policy should state that administrators are monitored, and important changes should need a second person’s approval. Administrators should have separate daily and admin accounts with the least privilege they need.

**Tools:** PAM can limit admin access to approved times and record sessions [\[21\]](../docs/references.md#ref21). File auditing covers sensitive folders. Logs should go straight to a central system, such as Wazuh, that the administrator cannot edit.

**Review:** the SOC, not the administrator, should review privileged activity regularly. It should alert on audit policy changes (4719) and cleared logs (1102), because these can hide misuse. In Lab 4, Wazuh rated an audit policy change by the main account as high, even though it was planned.

**5. Explain the instructor’s security camera analogy and how it applies to log monitoring.**

The instructor said that if security cameras are installed everywhere, there should also be one in the CEO’s office. The point is that monitoring is fair and useful only when it has no exceptions. Logs work like cameras: they do not normally stop an action, but they record who did what and when. If administrators or senior leaders are left out, the people with the most power become a blind spot. A camera is also of little use if the person being recorded controls the footage. In the same way, someone other than the administrator, normally the SOC, should store and review the administrator’s logs. The SOC’s own activity should be logged too, so that control is not in one person’s hands.

## Assignment C18-HW-20261229-03: Practical implementation

Labs 1 and 2 were completed in the virtual lab described at the start of this report. The table shows where each required item can be found.

**Table 9.** Evidence for assignment 03

| Required item | Where to find it |
|---|---|
| Failed logons (4625), filtered list and details | Lab 1, Figures 7 and 8 |
| Successful logon (4624), event details | Lab 1, Figure 9 |
| All logon events listed together | Lab 1, Figure 10 |
| Audit policy | Lab environment and setup, Figure 1 |
| Folder auditing entry | Lab 2, Figures 13 and 14 |
| File modification (4663) | Lab 2, Figure 18 |
| File deletion (4660 and 4659) | Lab 2, Figures 19 and 20 |
| Event tables | Lab 1, Table 3 and Lab 2, Table 4 |
| Short explanations | Lab 1, “Spotting brute force”; Lab 2, “Accountability and integrity” |

**Main results.** The number of 4625 events matched the number of wrong passwords (five), and each correct logon produced a 4624. In the file audit, every change by labuser1 and every deletion by labuser2 was linked to the correct account.

**Difference from the handout.** The handout expects a deletion to appear as 4663 or 4660. On this Windows 11 VM, the `del` command was logged as 4659 instead, so 4659 was added to the search.

## Assignment C18-HW-20261229-04: Troubleshooting exercise

**1. A Kali VM running Snort cannot communicate with the other lab machines, even though iptables is installed. What did the instructor recommend, and when should a fresh machine be used?**

1. Check the current configuration first. Run `ip a` to see the address of each VM and `ip route` to see its network and gateway.
2. Compare the addresses. If the VMs are on different networks, set every network adapter to **bridged mode** on the same physical interface, as the instructor recommended, and restart the VMs.
3. Run `ping -c 4 <other VM address>` in both directions to test the connection.
4. If ping still fails, list the Kali firewall rules with `sudo iptables -L -n -v` and look for rules that drop traffic. Having iptables installed does not open or close anything by itself; the rules decide. Check the firewall on the target too, because Windows can block ping.
5. Use a fresh Kali machine only as a last resort, after these checks have failed. Save the Snort rules and notes first.

In Lab 5, all the tested VMs were already on 192.168.152.0/24, so the adapters did not need to change. A firewall rule was added so that Windows would answer ping.

**2. You filter the Windows Security log for 4625 but see no events, even though you entered wrong passwords. What could be the causes and how would you check them?**

1. **Not enough rights.** Open Event Viewer as an administrator, because the Security log cannot be read without admin rights.
2. **Wrong filter or time range.** Clear the filter, set the time to the last hour and enter only 4625.
3. **Failure auditing is off.** Run `auditpol /get /subcategory:"Logon"` to see the setting. If Failure is missing, turn it on with `auditpol /set /subcategory:"Logon" /success:enable /failure:enable` [\[3\]](../docs/references.md#ref3).
4. **Wrong computer.** Event 4625 is recorded on the computer where the logon was attempted [\[5\]](../docs/references.md#ref5), so check the target and not the attacker machine.
5. **The attempt never reached Windows.** For a remote test, check the address and the firewall. A blocked connection is not a failed logon.
6. **Old events were overwritten.** Check the date of the oldest event and increase the log size if needed.
7. Enter one more wrong password and refresh the log to confirm the fix.

**3. File auditing is enabled, but no 4663 events appear after a lab user edits a file in the audited folder. What would you check?**

1. **Audit policy.** Run `auditpol /get /subcategory:"File System"` and confirm that Success is enabled.
2. **Auditing entry on the folder.** The policy alone is not enough [\[7\]](../docs/references.md#ref7). Run `(Get-Acl <folder> -Audit).Audit`, or open Properties, Security, Advanced, Auditing.
3. **Details of the entry.** It should cover the right user or Everyone, include Write data and Append data, and apply to “This folder, subfolders and files”.
4. **The edit itself.** Confirm that the file was saved in the audited folder and that the user was allowed to change it. A denied edit does not create a normal 4663. In Lab 3, it appeared as a 4656 failure, and only after Handle Manipulation auditing was turned on.
5. **The filter.** Search by file name and time, and include 4656, 4659 and 4660 as well as 4663.
6. Fix the missing setting, edit the file again and refresh the log. Changes made before auditing was on cannot be recovered.

**4. Wazuh shows no authentication alerts after failed SSH logins on a monitored lab VM. What would you check?**

1. **Agent status.** Confirm in the dashboard that the agent is active. If it is not, restart it on the VM with `sudo systemctl restart wazuh-agent`.
2. **The right target.** Confirm that the SSH attempts went to the address of the monitored VM and reached a password prompt.
3. **The local log.** On Ubuntu, run `sudo journalctl -u ssh --since "15 min ago"` to show recent SSH messages. If the failures are not there, the problem is SSH and not Wazuh.
4. **Log collection.** Check that `/var/ossec/etc/ossec.conf` has a `<localfile>` entry for journald, or for `/var/log/auth.log` on systems without journald [\[24\]](../docs/references.md#ref24). Add it if it is missing, then restart the agent.
5. **Dashboard view.** Widen the time range, select the right agent, clear old filters and wait a short time before refreshing.
6. **What you expect to see.** Wazuh 5.0 has no built-in rule that counts repeated failures [\[13\]](../docs/references.md#ref13). Look for separate low findings, or create a monitor as in Lab 4.
7. Make one more failed login and confirm that a finding appears with the correct agent, time and source address.

## Assignment C18-HW-20261229-05: Security and Sysmon event IDs

The Security event descriptions and criticality ratings below come from Microsoft’s “Appendix L – Events to Monitor” [\[11\]](../docs/references.md#ref11), the instructor’s first choice of reference. The last column is my suggested review order.

**Table 10.** Windows Security event IDs for SOC monitoring

| Event ID | Description | Criticality | Review |
|---|---|---|---|
| 4719 | The system audit policy was changed | High | **First** |
| 1102 | The audit log was cleared | Medium to High | **First** |
| 4724 | An attempt was made to reset an account’s password | Medium | Second |
| 4625 | An account failed to log on | Low | Second, if repeated |
| 4624 | An account was successfully logged on | Low | Second, if after failures |
| 4672 | Special privileges were assigned to a new logon | Low | Third |
| 4720 | A user account was created | Low | Third |
| 4732 | A member was added to a security-enabled local group | Low | Third |
| 4740 | A user account was locked out | Low | Third |
| 4697 | An attempt was made to install a service | Low | Third |
| 4698 | A scheduled task was created | Low | Third |
| 4688 | A new process was created | Low | Third |
| 4648 | A logon was attempted using explicit credentials | Low | Third |
| 4663 | An attempt was made to access an object | Low | Third, unless the file is sensitive |
| 4660 | An object was deleted | Low | Third, unless the file is sensitive |

Sysmon is a Microsoft tool that adds more detailed activity logs to Windows. Microsoft’s Sysmon event page does not give criticality ratings [\[25\]](../docs/references.md#ref25), so the “Review” column is again my own suggestion. Sysmon was not used in the labs.

**Table 11.** Sysmon event IDs

| Event ID | Description | Review |
|---|---|---|
| 8 | CreateRemoteThread: a process created a thread in another process, a classic code injection method | **First** |
| 16 | The Sysmon configuration was changed | **First** |
| 10 | Process access: one process opened another process | Second |
| 1 | Process creation, with the full command line, parent process and file hashes | Second |
| 3 | Network connection made by a process (off by default) | Third |
| 11 | A file was created or overwritten | Third |
| 12–14 | Registry keys or values were created, changed, deleted or renamed | Third |
| 22 | DNS query made by a process | Third |

**Prioritisation note.** I would follow the session guidance: high and critical first, then medium, then low. Events 4719 and 1102 come first because someone who changes auditing or clears the log may be hiding other activity. Microsoft says that one occurrence of a high event should be investigated [\[11\]](../docs/references.md#ref11). Sysmon events 8 and 16 come first for similar reasons: one can show code injection, and the other can show that monitoring was changed.

Low events are still useful, but mostly as patterns. Many 4625 events from one address followed by a 4624 may mean that a password was guessed, so I would move that pattern up to second place. A 4663 or 4660 event on a payroll or HR file also deserves more attention than its low rating suggests. The best order therefore uses criticality first and context second.

## Assignment C18-HW-20261229-06: Interview preparation

**1. What is the difference between Event ID 4624 and Event ID 4625, and how would you use them in an investigation?**

Event 4624 is a successful logon and 4625 is a failed one. I would filter both for the affected account and time, then compare the account, logon type and source address. Many 4625 events from one address suggest password guessing, and a 4624 from the same address soon after suggests that it worked. I would then check what the account did after that logon. In my lab, the sub status code also showed whether the password was wrong or the user did not exist.

**2. How would you detect an insider threat when the user is authorised to access the data?**

Access control will not flag them, so I would look at behaviour. I would turn on file auditing for sensitive folders and send the logs to a SIEM. Then I would look for unusual deletions, large numbers of changes, odd hours, or people editing records about themselves. I would confirm the finding with logon events and the source computer. In my lab, two users had the same rights, and event 4663 showed which one changed the attendance file.

**3. What is file integrity, and how can audit logs help protect it?**

File integrity means that a file has not been changed, damaged or deleted without authorisation. Audit logs help by recording which account changed the file and when, which discourages misuse and supports an investigation. They detect a change but do not prevent or undo it, so permissions and backups are also needed. File integrity monitoring adds more detail. In my lab, Wazuh showed the exact change from “Present” to “late”.

**4. Explain RBAC and its limitations.**

RBAC assigns permissions to roles, and users receive them through their role. It is easier to manage than separate permissions for each person and supports least privilege. For example, an executive may only read a report while a manager can edit it. Its main limitation is that it cannot tell apart people in the same role or judge whether an allowed change is honest. Roles can also collect too many rights over time. I would combine RBAC with audit logs and regular access reviews.

**5. What is Privileged Access Management, and why is it important?**

PAM is a set of controls and tools for accounts with high privileges, such as administrators. It can give access only when needed, limit it to what the task requires, and monitor and record sessions. It matters because one stolen or misused admin account can affect many systems and may be used to hide evidence. PAM also gives auditors a clear record of who used privileged access and when.

**6. Why should administrators’ activities be monitored by a separate team such as the SOC?**

An administrator who reviews their own logs could ignore, change or delete evidence. A separate team provides independent review and separation of duties. Logs should be sent to a system that the administrator cannot control. The SOC can then check important actions, such as audit policy changes, new admin accounts and cleared logs. This also protects honest administrators, because the record can show that their work was approved.

**7. What is the difference between brute-force, dictionary and denial-of-service attacks?**

A brute-force attack tries many possible passwords until one works. A dictionary attack is a more focused form that uses a list of common words or passwords [\[26\]](../docs/references.md#ref26). Both try to gain access and often leave many failed logons. A denial-of-service attack has a different goal: it makes a service slow or unavailable, for example by using up its resources [\[27\]](../docs/references.md#ref27). In short, the first two threaten confidentiality, while DoS threatens availability.

**8. How do you prioritise alerts or events during SOC monitoring?**

I start with high and critical alerts, then medium, then low. Next, I consider context: how important the system is, whether the account is privileged, how often the event occurs and whether the attack may have succeeded. In my lab, ten failed logons were each rated low, but together they looked like brute force. A successful logon after failures was only informational, yet I would check it quickly. I record my reasoning and escalate when I find signs of compromise.
