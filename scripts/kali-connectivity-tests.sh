#!/usr/bin/env bash
# Lab 5: checks the network settings of Kali and pings the other VMs.
# Only use this against machines that you own or may test.
# Run on the Kali lab VM. Change the addresses to match your own lab.

ip a
ip route
ping -c 4 192.168.152.139
ping -c 4 192.168.152.140
ping -c 4 192.168.152.141
