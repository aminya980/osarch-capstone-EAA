param(
    [Parameter(Mandatory)][string]$Login,
    [Parameter(Mandatory)][string]$FullName,
    [Parameter(Mandatory)][string]$Group,
    [string]$LinuxUser = 'aminam',
    [string]$LinuxHost = '192.168.56.20'
)
$ErrorActionPreference = 'Stop'

# 1. Checks
$me = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (-not $me.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Run PowerShell as Administrator.' }
if ($Login -cnotmatch '^[a-z][a-z0-9-]{0,19}$') { throw 'Login: a-z, 0-9, hyphen; starts with a letter; max 20.' }
if ($Group -cnotmatch '^[a-z][a-z0-9-]*$') { throw 'Group: a-z, 0-9, hyphen; starts with a letter.' }
if ($Login -eq $Group) { throw 'Login and group must be different.' }
if ($FullName.Contains("'")) { throw 'Full name must not contain a single quote.' }

# 2. Group
if (Get-LocalGroup -Name $Group -ErrorAction SilentlyContinue) { "Group $Group already exists" }
else { New-LocalGroup -Name $Group | Out-Null; "Group $Group created" }

# 3. User
if (Get-LocalUser -Name $Login -ErrorAction SilentlyContinue) { "User $Login already exists" }
else {
    $password = Read-Host "Temporary password for $Login" -AsSecureString
    New-LocalUser -Name $Login -FullName $FullName -Password $password | Out-Null
    "User $Login created"
}

# 4. Membership: own group and the built-in Users group (by SID)
try { Add-LocalGroupMember -Group $Group -Member $Login; "Added to $Group" }
catch [Microsoft.PowerShell.Commands.MemberExistsException] { "Already in $Group" }
try { Add-LocalGroupMember -SID 'S-1-5-32-545' -Member $Login; 'Added to Users' }
catch [Microsoft.PowerShell.Commands.MemberExistsException] { 'Already in Users' }

# 5. Folder: only the employee, Administrators and SYSTEM
$folder = "C:\Company\$Login"
if (Test-Path $folder) { "Folder $folder already exists" }
else { New-Item -ItemType Directory -Path $folder | Out-Null; "Folder $folder created" }
icacls $folder /inheritance:r /grant:r "${Login}:(OI)(CI)M" '*S-1-5-32-544:(OI)(CI)F' '*S-1-5-18:(OI)(CI)F' | Out-Null
if ($LASTEXITCODE -ne 0) { throw 'icacls failed.' }

# 6. The same employee on Linux
ssh -t "$LinuxUser@$LinuxHost" "sudo bash ~/capstone/scripts/bash/onboard.sh $Login '$FullName' $Group"
if ($LASTEXITCODE -ne 0) { Write-Error 'Linux part failed. Check SSH and the Linux script.' }
