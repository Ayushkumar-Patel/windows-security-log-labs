# Turns on auditing, creates the six practice users and opens ping and SMB to the lab.
# Run on the Windows lab VM in an administrator PowerShell window.
# Change the 192.168.152.x addresses to match your own lab.

auditpol /set /subcategory:"Logon" /success:enable /failure:enable
auditpol /set /subcategory:"File System" /success:enable /failure:enable
auditpol /get /subcategory:"File System"

$pw = Read-Host "Lab password" -AsSecureString
foreach ($u in 'labuser1','labuser2','exec1','mgr1','peer1','peer2') {
  New-LocalUser -Name $u -Password $pw
  Add-LocalGroupMember -Group 'Users' -Member $u
}
Get-LocalUser

New-NetFirewallRule -DisplayName "LAB ping" -Direction Inbound -Protocol ICMPv4 -IcmpType 8 -RemoteAddress 192.168.152.0/24 -Action Allow
New-NetFirewallRule -DisplayName "LAB SMB" -Direction Inbound -Protocol TCP -LocalPort 445 -RemoteAddress 192.168.152.133,192.168.152.144 -Action Allow
