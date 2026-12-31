# Lab 5: Connectivity between virtual machines

[Back to the main page](../README.md)

**Objective:** confirm that the virtual machines can communicate before running the other labs. This lab was completed first.

```powershell
New-NetFirewallRule -DisplayName "LAB ping" -Direction Inbound -Protocol ICMPv4 -IcmpType 8 -RemoteAddress 192.168.152.0/24 -Action Allow
```

**What it does:** Allows the Windows VM to answer ping requests, but only from the lab network.

![The LAB ping firewall rule was created and enabled.](../screenshots/lab-5/L5-0-windows-firewall-rule.png)

*Figure 40. The LAB ping firewall rule was created and enabled.*

```bash
ip a
```

**What it does:** Lists the network interfaces and IP addresses on Kali.

![Kali has the address 192.168.152.133 on eth0.](../screenshots/lab-5/L5-2a-kali-ip-a.png)

*Figure 41. Kali has the address 192.168.152.133 on eth0.*

```bash
ip route
```

**What it does:** Shows which network and gateway Kali uses to send traffic.

![Kali is directly connected to 192.168.152.0/24.](../screenshots/lab-5/L5-2b-kali-ip-route.png)

*Figure 42. Kali is directly connected to 192.168.152.0/24.*

```bash
ping -c 4 192.168.152.139
ping -c 4 192.168.152.140
ping -c 4 192.168.152.141
```

**What it does:** Sends four test packets each to Ubuntu, Windows and Wazuh to check that they respond.

![All three machines reply with 0% packet loss.](../screenshots/lab-5/L5-3-kali-pings.png)

*Figure 43. All three machines reply with 0% packet loss.*

```powershell
ping 192.168.152.133
```

**What it does:** Checks the opposite direction, from Windows to Kali.

![Windows reaches Kali with 0% packet loss.](../screenshots/lab-5/L5-4a-windows-ping-kali.png)

*Figure 44. Windows reaches Kali with 0% packet loss.*

```powershell
Test-NetConnection 192.168.152.141 -Port 1514
```

**What it does:** Checks whether Windows can open a connection to TCP port 1514 on the Wazuh server.

![The connection to port 1514 succeeded.](../screenshots/lab-5/L5-4b-windows-port-1514.png)

*Figure 45. The connection to port 1514 succeeded.*

![All three Wazuh agents are active.](../screenshots/lab-5/L5-5-wazuh-agents-active.png)

*Figure 46. All three Wazuh agents are active.*

## Troubleshooting log

**Table 8.** Issues checked

| Item | Check | Outcome |
|---|---|---|
| Windows and ping | Windows normally blocks incoming ping requests | Added a firewall rule limited to the lab network |
| Bridged adapters | The handout suggests bridged mode when VMs cannot communicate | Not needed: the machines were on the same network and all tests passed, so the adapters were left unchanged |
| Wazuh agents | Agent status in the dashboard | All three agents active |
