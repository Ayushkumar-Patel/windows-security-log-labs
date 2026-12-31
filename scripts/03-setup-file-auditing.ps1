# Lab 2: creates the shared folder and adds the auditing entry to C:\LabData.
# Run on the Windows lab VM in an administrator PowerShell window.

New-Item -ItemType Directory -Path C:\LabData\SharedRecords -Force
Set-Content C:\LabData\SharedRecords\records.txt -Value 'Asha,Present','Ravi,Absent'
icacls C:\LabData\SharedRecords /grant "labuser1:(OI)(CI)M" "labuser2:(OI)(CI)M"

$acl = Get-Acl C:\LabData -Audit
$rule = New-Object System.Security.AccessControl.FileSystemAuditRule('Everyone','WriteData,AppendData,Delete,DeleteSubdirectoriesAndFiles','ContainerInherit,ObjectInherit','None','Success,Failure')
$acl.AddAuditRule($rule)
Set-Acl C:\LabData $acl
(Get-Acl C:\LabData\SharedRecords -Audit).Audit
