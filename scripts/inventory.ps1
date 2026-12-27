param(
    [string]$LinuxUser = 'aminam',
    [string]$LinuxHost = '192.168.56.20'
)
$ErrorActionPreference = 'Stop'

$os   = Get-CimInstance Win32_OperatingSystem
$cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1
$pc   = Get-CimInstance Win32_ComputerSystem
$disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"

$windows = [pscustomobject]@{
    Hostname     = $env:COMPUTERNAME
    OS           = $os.Caption
    CPU          = $cpu.Name.Trim()
    RAM_GB       = [math]::Round($pc.TotalPhysicalMemory / 1GB)
    DiskTotal_GB = [math]::Round($disk.Size / 1GB)
    DiskFree_GB  = [math]::Round($disk.FreeSpace / 1GB)
    CollectedAt  = Get-Date -Format 'yyyy-MM-dd HH:mm'
}

# Linux prints one CSV line with the same columns
$linux = ssh "$LinuxUser@$LinuxHost" "bash ~/capstone/scripts/bash/inventory.sh"
if ($LASTEXITCODE -ne 0 -or -not $linux) { throw 'Linux is unreachable. CSV was not written.' }

$file = Join-Path $PSScriptRoot '..\..\evidence\inventory.csv'
$lines = @($windows | ConvertTo-Csv -NoTypeInformation) + $linux
$lines | Set-Content -Path $file -Encoding UTF8
"Saved: $file"
