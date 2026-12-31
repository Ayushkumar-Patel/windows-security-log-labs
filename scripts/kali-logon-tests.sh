#!/usr/bin/env bash
# Labs 1 and 4: failed and successful logons over SMB and SSH, then a burst of ten failures.
# Only use this against machines that you own or may test.
# Run on the Kali lab VM. Change the addresses to match your own lab.

# Lab 1: wrong password, unknown user, then a correct logon (asks for the password)
smbclient '//192.168.152.140/IPC$' -U 'labuser1%WrongPass1' -c exit
smbclient '//192.168.152.140/IPC$' -U 'nosuchuser%WrongPass1' -c exit
smbclient '//192.168.152.140/IPC$' -U labuser1 -c exit

# Lab 4: SSH logons to Ubuntu (type wrong passwords, then the correct one)
ssh wronguser@192.168.152.139
ssh ubuntu@192.168.152.139

# Lab 4: ten failed SMB logons in a row
for i in $(seq 1 10); do smbclient '//192.168.152.140/IPC$' -U 'nosuchuser%wrong' -c exit; done
