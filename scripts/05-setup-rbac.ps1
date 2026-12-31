# Lab 3: creates the role groups, folders and permissions.
# Run on the Windows lab VM in an administrator PowerShell window.
# Run 01 and 03 first.

New-LocalGroup -Name Executives
New-LocalGroup -Name Managers

Add-LocalGroupMember -Group Executives -Member exec1
Add-LocalGroupMember -Group Managers -Member mgr1

Get-LocalGroupMember Executives
Get-LocalGroupMember Managers

New-Item -ItemType Directory -Path C:\LabData\Hierarchy, C:\LabData\Peers -Force

Set-Content C:\LabData\Hierarchy\report.txt -Value 'Quarterly report v1'
Set-Content C:\LabData\Peers\attendance.txt -Value 'Ravi,Unmarked'

icacls C:\LabData\Hierarchy /inheritance:r /grant "Executives:(OI)(CI)R" "Managers:(OI)(CI)M" "Administrators:(OI)(CI)F" "SYSTEM:(OI)(CI)F"

icacls C:\LabData\Peers /inheritance:r /grant "peer1:(OI)(CI)M" "peer2:(OI)(CI)M" "Administrators:(OI)(CI)F" "SYSTEM:(OI)(CI)F"

icacls C:\LabData\Hierarchy
icacls C:\LabData\Peers

auditpol /set /subcategory:"Handle Manipulation" /success:enable /failure:enable
