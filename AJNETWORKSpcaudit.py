from pathlib import Path
import zipfile, textwrap

out = Path("/mnt/data/ajnetworks_pc_audit")
out.mkdir(parents=True, exist_ok=True)

script = r'''#requires -Version 5.1
<#
AJNETWORKS PC Audit
Read-only Windows hardware, OS, storage and security inventory.
Compatible with Windows PowerShell 5.1. No admin rights required for most checks.

Usage:
  powershell.exe -ExecutionPolicy Bypass -File .\AJNETWORKS-PC-Audit.ps1

Optional:
  .\AJNETWORKS-PC-Audit.ps1 -IncludeIdentifiers
  .\AJNETWORKS-PC-Audit.ps1 -OutputDirectory "D:\PC-Audits"

The default report omits serial numbers, UUIDs and MAC addresses.
This script does NOT benchmark performance, validate authenticity, scan for malware,
change settings, install software, or guarantee that a used PC is genuine.
#>

[CmdletBinding()]
param(
    [string]$OutputDirectory = (Join-Path ([Environment]::GetFolderPath('Desktop')) 'PC-Audits'),
    [switch]$IncludeIdentifiers
)

$ErrorActionPreference = 'SilentlyContinue'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$computer = $env:COMPUTERNAME
$reportDir = Join-Path $OutputDirectory "$computer-$timestamp"
New-Item -ItemType Directory -Path $reportDir -Force | Out-Null

$report = [ordered]@{
    GeneratedAt = (Get-Date).ToString('o')
    ComputerName = $computer
    RunAs = "$env:USERDOMAIN\$env:USERNAME"
    IdentifierDisclosure = [bool]$IncludeIdentifiers
    System = $null
    OperatingSystem = $null
    Processor = @()
    MemoryModules = @()
    Graphics = @()
    Disks = @()
    Partitions = @()
    Volumes = @()
    NetworkAdapters = @()
    Batteries = @()
    Bios = $null
    SecureBoot = $null
    TPM = $null
    Virtualization = $null
    HotFixes = @()
    Notes = @()
}

function Add-Note([string]$Message) {
    $report.Notes += $Message
}

function Get-SafeValue($Value) {
    if ($null -eq $Value) { return $null }
    return $Value
}

Write-Host "`nAJNETWORKS PC Audit" -ForegroundColor Cyan
Write-Host "Collecting read-only system information..." -ForegroundColor Gray

# System
try {
    $cs = Get-CimInstance Win32_ComputerSystem
    $report.System = [ordered]@{
        Manufacturer = $cs.Manufacturer
        Model = $cs.Model
        SystemType = $cs.SystemType
        TotalPhysicalMemoryGB = [math]::Round($cs.TotalPhysicalMemory / 1GB, 2)
        NumberOfLogicalProcessors = $cs.NumberOfLogicalProcessors
        PCSystemType = $cs.PCSystemType
        HypervisorPresent = $cs.HypervisorPresent
        Domain = $cs.Domain
    }
} catch { Add-Note "Could not collect system information: $($_.Exception.Message)" }

# OS and registry build details
try {
    $os = Get-CimInstance Win32_OperatingSystem
    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $report.OperatingSystem = [ordered]@{
        Caption = $os.Caption
        Version = $os.Version
        BuildNumber = $os.BuildNumber
        Architecture = $os.OSArchitecture
        InstallDate = $os.InstallDate
        LastBootUpTime = $os.LastBootUpTime
        ProductNameRegistry = $cv.ProductName
        EditionID = $cv.EditionID
        DisplayVersion = $cv.DisplayVersion
        CurrentBuild = $cv.CurrentBuild
        UBR = $cv.UBR
        InstallationType = $cv.InstallationType
    }
} catch { Add-Note "Could not collect OS details: $($_.Exception.Message)" }

# CPU
try {
    $report.Processor = @(Get-CimInstance Win32_Processor | ForEach-Object {
        [ordered]@{
            Name = $_.Name
            Manufacturer = $_.Manufacturer
            Cores = $_.NumberOfCores
            LogicalProcessors = $_.NumberOfLogicalProcessors
            MaxClockSpeedMHz = $_.MaxClockSpeed
            CurrentClockSpeedMHz = $_.CurrentClockSpeed
            ArchitectureCode = $_.Architecture
            VirtualizationFirmwareEnabled = $_.VirtualizationFirmwareEnabled
            SecondLevelAddressTranslationExtensions = $_.SecondLevelAddressTranslationExtensions
            Status = $_.Status
        }
    })
} catch { Add-Note "Could not collect processor details." }

# Physical memory modules
try {
    $report.MemoryModules = @(Get-CimInstance Win32_PhysicalMemory | ForEach-Object {
        $item = [ordered]@{
            CapacityGB = [math]::Round($_.Capacity / 1GB, 2)
            Manufacturer = ($_.Manufacturer -as [string]).Trim()
            PartNumber = ($_.PartNumber -as [string]).Trim()
            SpeedMHz = $_.Speed
            ConfiguredClockSpeedMHz = $_.ConfiguredClockSpeed
            FormFactorCode = $_.FormFactor
            MemoryTypeCode = $_.SMBIOSMemoryType
            DeviceLocator = $_.DeviceLocator
            BankLabel = $_.BankLabel
        }
        if ($IncludeIdentifiers) { $item.SerialNumber = $_.SerialNumber }
        [pscustomobject]$item
    })
} catch { Add-Note "Could not collect memory module details." }

# Graphics
try {
    $report.Graphics = @(Get-CimInstance Win32_VideoController | ForEach-Object {
        [ordered]@{
            Name = $_.Name
            DriverVersion = $_.DriverVersion
            VideoProcessor = $_.VideoProcessor
            AdapterRAM_GB = if ($_.AdapterRAM) { [math]::Round($_.AdapterRAM / 1GB, 2) } else { $null }
            CurrentResolution = if ($_.CurrentHorizontalResolution) {
                "$($_.CurrentHorizontalResolution)x$($_.CurrentVerticalResolution)"
            } else { $null }
            RefreshRateHz = $_.CurrentRefreshRate
            Status = $_.Status
        }
    })
} catch { Add-Note "Could not collect graphics details." }

# Physical disks and storage reliability
try {
    $physical = @(Get-PhysicalDisk)
    $report.Disks = @($physical | ForEach-Object {
        $d = [ordered]@{
            FriendlyName = $_.FriendlyName
            Manufacturer = $_.Manufacturer
            Model = $_.Model
            MediaType = "$($_.MediaType)"
            BusType = "$($_.BusType)"
            SizeGB = [math]::Round($_.Size / 1GB, 2)
            HealthStatus = "$($_.HealthStatus)"
            OperationalStatus = ($_.OperationalStatus -join ',')
            FirmwareVersion = $_.FirmwareVersion
            PhysicalLocation = $_.PhysicalLocation
        }
        if ($IncludeIdentifiers) { $d.SerialNumber = $_.SerialNumber }
        [pscustomobject]$d
    })
} catch {
    Add-Note "Get-PhysicalDisk unavailable; falling back to Win32_DiskDrive."
    try {
        $report.Disks = @(Get-CimInstance Win32_DiskDrive | ForEach-Object {
            $d = [ordered]@{
                Model = $_.Model
                InterfaceType = $_.InterfaceType
                MediaType = $_.MediaType
                SizeGB = [math]::Round($_.Size / 1GB, 2)
                FirmwareRevision = $_.FirmwareRevision
                Status = $_.Status
            }
            if ($IncludeIdentifiers) { $d.SerialNumber = $_.SerialNumber }
            [pscustomobject]$d
        })
    } catch { Add-Note "Could not collect disk details." }
}

# Disk partition layout
try {
    $report.Partitions = @(Get-Disk | ForEach-Object {
        $disk = $_
        Get-Partition -DiskNumber $disk.Number | ForEach-Object {
            [ordered]@{
                DiskNumber = $disk.Number
                DiskModel = $disk.FriendlyName
                PartitionNumber = $_.PartitionNumber
                DriveLetter = $_.DriveLetter
                Type = "$($_.Type)"
                GptType = $_.GptType
                SizeGB = [math]::Round($_.Size / 1GB, 3)
                IsBoot = $_.IsBoot
                IsSystem = $_.IsSystem
                IsHidden = $_.IsHidden
                OffsetGB = [math]::Round($_.Offset / 1GB, 3)
            }
        }
    })
} catch { Add-Note "Could not collect partition layout." }

# Volumes
try {
    $report.Volumes = @(Get-Volume | ForEach-Object {
        [ordered]@{
            DriveLetter = $_.DriveLetter
            FileSystemLabel = $_.FileSystemLabel
            FileSystem = "$($_.FileSystem)"
            DriveType = "$($_.DriveType)"
            HealthStatus = "$($_.HealthStatus)"
            SizeGB = [math]::Round($_.Size / 1GB, 2)
            FreeGB = [math]::Round($_.SizeRemaining / 1GB, 2)
            AllocationUnitSize = $_.AllocationUnitSize
        }
    })
} catch { Add-Note "Could not collect volume details." }

# Network adapters; MAC addresses are omitted unless explicitly requested
try {
    $report.NetworkAdapters = @(Get-NetAdapter -Physical | ForEach-Object {
        $n = [ordered]@{
            Name = $_.Name
            InterfaceDescription = $_.InterfaceDescription
            Status = "$($_.Status)"
            LinkSpeed = "$($_.LinkSpeed)"
            MediaType = "$($_.MediaType)"
            DriverInformation = $_.DriverInformation
        }
        if ($IncludeIdentifiers) { $n.MacAddress = $_.MacAddress }
        [pscustomobject]$n
    })
} catch {
    try {
        $report.NetworkAdapters = @(Get-CimInstance Win32_NetworkAdapter | Where-Object {
            $_.PhysicalAdapter -eq $true
        } | ForEach-Object {
            [ordered]@{
                Name = $_.Name
                Manufacturer = $_.Manufacturer
                AdapterType = $_.AdapterType
                NetEnabled = $_.NetEnabled
                Speed = $_.Speed
            }
        })
    } catch { Add-Note "Could not collect network adapter details." }
}

# Battery
try {
    $report.Batteries = @(Get-CimInstance Win32_Battery | ForEach-Object {
        [ordered]@{
            Name = $_.Name
            Manufacturer = $_.Manufacturer
            Chemistry = $_.Chemistry
            DesignVoltage = $_.DesignVoltage
            EstimatedChargeRemainingPercent = $_.EstimatedChargeRemaining
            BatteryStatus = $_.BatteryStatus
            Status = $_.Status
        }
    })
} catch { Add-Note "Could not collect battery details." }

# BIOS (serial omitted by default)
try {
    $bios = Get-CimInstance Win32_BIOS
    $report.Bios = [ordered]@{
        Manufacturer = $bios.Manufacturer
        SMBIOSBIOSVersion = $bios.SMBIOSBIOSVersion
        ReleaseDate = $bios.ReleaseDate
        Version = $bios.Version
    }
    if ($IncludeIdentifiers) {
        $report.Bios.SerialNumber = $bios.SerialNumber
    }
} catch { Add-Note "Could not collect BIOS details." }

# Secure Boot
try {
    $secureBoot = Confirm-SecureBootUEFI
    $report.SecureBoot = $secureBoot
} catch {
    $report.SecureBoot = "Unavailable (legacy boot, permissions, or unsupported firmware)"
}

# TPM
try {
    $tpm = Get-Tpm
    $report.TPM = [ordered]@{
        TpmPresent = $tpm.TpmPresent
        TpmReady = $tpm.TpmReady
        TpmEnabled = $tpm.TpmEnabled
        TpmActivated = $tpm.TpmActivated
        ManufacturerIdTxt = $tpm.ManufacturerIdTxt
        ManufacturerVersion = $tpm.ManufacturerVersion
    }
} catch { $report.TPM = "Unavailable" }

# Virtualization
try {
    $report.Virtualization = [ordered]@{
        HypervisorPresent = (Get-CimInstance Win32_ComputerSystem).HypervisorPresent
        VirtualizationFirmwareEnabled = (Get-CimInstance Win32_Processor |
            Select-Object -First 1 -ExpandProperty VirtualizationFirmwareEnabled)
        SLAT = (Get-CimInstance Win32_Processor |
            Select-Object -First 1 -ExpandProperty SecondLevelAddressTranslationExtensions)
    }
} catch { Add-Note "Could not collect virtualization details." }

# Recent hotfixes
try {
    $report.HotFixes = @(Get-HotFix | Sort-Object InstalledOn -Descending |
        Select-Object -First 10 HotFixID, InstalledOn, Description)
} catch { Add-Note "Could not collect hotfix information." }

# Write JSON
$jsonPath = Join-Path $reportDir 'PC-Audit.json'
$report | ConvertTo-Json -Depth 8 | Set-Content -Path $jsonPath -Encoding UTF8

# Write readable text report
$txtPath = Join-Path $reportDir 'PC-Audit.txt'
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("AJNETWORKS PC AUDIT")
$lines.Add("Generated: $($report.GeneratedAt)")
$lines.Add("Computer: $computer")
$lines.Add("Identifiers included: $IncludeIdentifiers")
$lines.Add("")
foreach ($section in @('System','OperatingSystem','Processor','MemoryModules','Graphics','Disks','Partitions','Volumes','NetworkAdapters','Batteries','Bios','SecureBoot','TPM','Virtualization','HotFixes','Notes')) {
    $lines.Add("=== $section ===")
    $value = $report[$section]
    if ($null -eq $value -or ($value -is [array] -and $value.Count -eq 0)) {
        $lines.Add("(No data reported)")
    } else {
        $lines.Add(($value | Format-List * | Out-String).TrimEnd())
    }
    $lines.Add("")
}
$lines | Set-Content -Path $txtPath -Encoding UTF8

# Battery report (optional Windows utility; does not change battery settings)
try {
    $batteryPath = Join-Path $reportDir 'Battery-Report.html'
    & powercfg.exe /batteryreport /output $batteryPath 2>$null | Out-Null
    if (-not (Test-Path $batteryPath)) { Add-Note "Battery report could not be generated." }
} catch { Add-Note "Battery report unavailable." }

Write-Host "`nAudit complete." -ForegroundColor Green
Write-Host "Report folder: $reportDir" -ForegroundColor Cyan
Write-Host "Text report:   $txtPath"
Write-Host "JSON report:   $jsonPath"
if (Test-Path (Join-Path $reportDir 'Battery-Report.html')) {
    Write-Host "Battery:       $(Join-Path $reportDir 'Battery-Report.html')"
}
Write-Host "`nReview the report before sharing it. Use -IncludeIdentifiers only when you intentionally need serial/MAC identifiers." -ForegroundColor Yellow
'''

readme = """AJNETWORKS PC AUDIT — QUICK START

Purpose
-------
A read-only Windows PowerShell 5.1 inventory script for checking a computer's
reported hardware, OS, storage layout, memory modules, graphics, network
adapters, battery, BIOS, Secure Boot, TPM and virtualization.

Run
---
1. Extract the ZIP or save AJNETWORKS-PC-Audit.ps1.
2. Open Windows PowerShell (Administrator is not normally required).
3. Change to the folder containing the script.
4. Run:

   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\\AJNETWORKS-PC-Audit.ps1

Reports are saved under Desktop\\PC-Audits\\<COMPUTER>-<timestamp>\\

Optional serial/MAC identifiers
--------------------------------
By default the report omits BIOS serial number, disk serial numbers and MAC
addresses. Only include them when you intentionally need them:

   .\\AJNETWORKS-PC-Audit.ps1 -IncludeIdentifiers

Save elsewhere
--------------
   .\\AJNETWORKS-PC-Audit.ps1 -OutputDirectory "D:\\PC-Audits"

What this script does NOT prove
-------------------------------
- It does not authenticate that components are genuine.
- It does not benchmark CPU, GPU, SSD or RAM performance.
- It does not certify battery health; the battery report is supporting evidence.
- It does not detect all malware or modified firmware.
- Windows/CIM/firmware data can be missing, stale or misreported.
- A seller could alter software-reported values. Cross-check BIOS/UEFI, physical
  labels, manufacturer support/serial lookup, device manager, SMART/diagnostics,
  and run independent benchmarks and memory/storage tests.

Safety
------
The script is read-only apart from creating its report folder/files and asking
Windows powercfg to generate a battery report. It does not partition disks,
format drives, install software, change security settings or activate Windows.

Before sharing reports publicly, inspect them for personal information.
The default report excludes serial numbers and MAC addresses, but still
contains device model, hostname and other system details.
"""
(out / "AJNETWORKS-PC-Audit.ps1").write_text(script, encoding="utf-8")
(out / "README.txt").write_text(readme, encoding="utf-8")

zip_path = Path("/mnt/data/AJNETWORKS-PC-Audit-Kit.zip")
with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as z:
    z.write(out / "AJNETWORKS-PC-Audit.ps1", "AJNETWORKS-PC-Audit.ps1")
    z.write(out / "README.txt", "README.txt")

print("Created:")
print("/mnt/data/ajnetworks_pc_audit/AJNETWORKS-PC-Audit.ps1")
print("/mnt/data/AJNETWORKS-PC-Audit-Kit.zip")
