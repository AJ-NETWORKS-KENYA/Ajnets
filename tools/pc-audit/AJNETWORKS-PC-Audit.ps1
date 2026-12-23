#requires -Version 5.1
<#
AJNETWORKS PC Audit
Read-only Windows hardware, OS, storage, battery, and security inventory.
Designed as an instant "source of truth" check on any Windows 10/11 PC
(including brand-new or store-bought machines with nothing else installed).

Zero-hassle usage:
  Double-click Run-PC-Audit.cmd
  OR run in PowerShell:
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\AJNETWORKS-PC-Audit.ps1

Optional:
  .\AJNETWORKS-PC-Audit.ps1 -IncludeIdentifiers
  .\AJNETWORKS-PC-Audit.ps1 -OutputDirectory "D:\PC-Audits"
  .\AJNETWORKS-PC-Audit.ps1 -PauseOnExit

The default report omits serial numbers, UUIDs, and MAC addresses.
This script does NOT benchmark performance, scan for malware, change settings,
or install software.
#>

[CmdletBinding()]
param(
    [string]$OutputDirectory = '',
    [switch]$IncludeIdentifiers,
    [switch]$PauseOnExit
)

$ErrorActionPreference = 'Stop'
$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$computer = $env:COMPUTERNAME

if ([string]::IsNullOrWhiteSpace($OutputDirectory)) {
    $desktop = [Environment]::GetFolderPath('Desktop')
    if ([string]::IsNullOrWhiteSpace($desktop) -and $env:USERPROFILE) {
        $candidate = Join-Path $env:USERPROFILE 'Desktop'
        try {
            if (Test-Path $candidate -ErrorAction SilentlyContinue) { $desktop = $candidate }
        } catch {}
    }
    $baseDir = if (-not [string]::IsNullOrWhiteSpace($desktop)) {
        $desktop
    } elseif ($PSScriptRoot) {
        $PSScriptRoot
    } else {
        $env:TEMP
    }
    $OutputDirectory = Join-Path $baseDir 'PC-Audits'
}

$reportDir = Join-Path $OutputDirectory "$computer-$timestamp"
try {
    New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
} catch {
    $fallbackBase = if ($PSScriptRoot) { $PSScriptRoot } else { $env:TEMP }
    $reportDir = Join-Path (Join-Path $fallbackBase 'PC-Audits') "$computer-$timestamp"
    New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
}

$report = [ordered]@{
    GeneratedAt          = (Get-Date).ToString('o')
    ComputerName         = $computer
    RunAs                = "$env:USERDOMAIN\$env:USERNAME"
    IdentifierDisclosure = [bool]$IncludeIdentifiers
    System               = $null
    OperatingSystem      = $null
    WindowsActivation    = $null
    Processor            = @()
    MemoryModules        = @()
    MemorySummary        = $null
    Graphics             = @()
    Disks                = @()
    Partitions           = @()
    Volumes              = @()
    BitLocker            = @()
    NetworkAdapters      = @()
    Batteries            = @()
    Bios                 = $null
    SecureBoot           = $null
    TPM                  = $null
    Virtualization       = $null
    HotFixes             = @()
    RedFlags             = @()
    Notes                = @()
}

function Add-Note([string]$Message) {
    $report.Notes += $Message
}

function Add-RedFlag([string]$Message) {
    $report.RedFlags += $Message
}

function Format-IsoDate($Value) {
    if ($null -eq $Value) { return $null }
    if ($Value -is [datetime]) { return $Value.ToString('o') }
    return "$Value"
}

function Get-MemoryTypeLabel($Code) {
    switch ([int]$Code) {
        20 { 'DDR' }
        21 { 'DDR2' }
        24 { 'DDR3' }
        26 { 'DDR4' }
        34 { 'DDR5' }
        default { "Code-$Code" }
    }
}

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "  AJNETWORKS PC AUDIT (READ-ONLY)" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Collecting hardware, storage, battery, and OS truth data..." -ForegroundColor Gray

# 1. System
$rawCs = $null
try {
    $rawCs = Get-CimInstance Win32_ComputerSystem
    $report.System = [ordered]@{
        Manufacturer              = $rawCs.Manufacturer
        Model                     = $rawCs.Model
        SystemFamily              = $rawCs.SystemFamily
        SystemSKUNumber           = $rawCs.SystemSKUNumber
        SystemType                = $rawCs.SystemType
        TotalPhysicalMemoryGB     = [math]::Round($rawCs.TotalPhysicalMemory / 1GB, 2)
        NumberOfLogicalProcessors = $rawCs.NumberOfLogicalProcessors
        PCSystemType              = $rawCs.PCSystemType
        HypervisorPresent         = $rawCs.HypervisorPresent
        Domain                    = $rawCs.Domain
    }
} catch { Add-Note "Could not collect system information: $($_.Exception.Message)" }

# 2. OS & Registry Build Details
try {
    $os = Get-CimInstance Win32_OperatingSystem
    $cv = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $uptime = if ($os.LastBootUpTime) { (Get-Date) - $os.LastBootUpTime } else { $null }
    $report.OperatingSystem = [ordered]@{
        Caption             = $os.Caption
        Version             = $os.Version
        BuildNumber         = $os.BuildNumber
        Architecture        = $os.OSArchitecture
        InstallDate         = Format-IsoDate $os.InstallDate
        LastBootUpTime      = Format-IsoDate $os.LastBootUpTime
        UptimeHours         = if ($uptime) { [math]::Round($uptime.TotalHours, 1) } else { $null }
        ProductNameRegistry = $cv.ProductName
        EditionID           = $cv.EditionID
        DisplayVersion      = $cv.DisplayVersion
        CurrentBuild        = $cv.CurrentBuild
        UBR                 = $cv.UBR
        InstallationType    = $cv.InstallationType
    }
} catch { Add-Note "Could not collect OS details: $($_.Exception.Message)" }

# 3. Windows Activation Status
try {
    $lic = Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" |
        Select-Object -First 1
    if ($lic) {
        $statusText = switch ([int]$lic.LicenseStatus) {
            0 { 'Unlicensed' }
            1 { 'Licensed (Activated)' }
            2 { 'OOB Grace' }
            3 { 'OOT Grace' }
            4 { 'Non-Genuine Grace' }
            5 { 'Notification' }
            6 { 'Extended Grace' }
            default { "Unknown ($($lic.LicenseStatus))" }
        }
        $report.WindowsActivation = [ordered]@{
            Name              = $lic.Name
            Description       = $lic.Description
            LicenseStatus     = $statusText
            LicenseStatusCode = $lic.LicenseStatus
            PartialProductKey = $lic.PartialProductKey
        }
        if ($lic.LicenseStatus -ne 1) {
            Add-RedFlag "Windows is NOT activated (Status: $statusText)."
        }
        if ($lic.Description -match 'VOLUME_KMSCLIENT') {
            Add-RedFlag "Windows is using a KMS volume license (common with store/pirated activators; verify genuine OEM/retail license)."
        }
    } else {
        $report.WindowsActivation = [ordered]@{ LicenseStatus = 'No active product key found' }
        Add-RedFlag "No Windows product key/license detected."
    }
} catch { Add-Note "Could not collect Windows activation status: $($_.Exception.Message)" }

# 4. CPU
$rawCpu = @()
try {
    $rawCpu = @(Get-CimInstance Win32_Processor)
    $report.Processor = @($rawCpu | ForEach-Object {
        [ordered]@{
            Name                                    = ($_.Name -as [string]).Trim()
            Manufacturer                            = $_.Manufacturer
            Cores                                   = $_.NumberOfCores
            LogicalProcessors                       = $_.NumberOfLogicalProcessors
            MaxClockSpeedMHz                        = $_.MaxClockSpeed
            CurrentClockSpeedMHz                    = $_.CurrentClockSpeed
            ArchitectureCode                        = $_.Architecture
            VirtualizationFirmwareEnabled           = $_.VirtualizationFirmwareEnabled
            SecondLevelAddressTranslationExtensions = $_.SecondLevelAddressTranslationExtensions
            Status                                  = $_.Status
        }
    })
} catch { Add-Note "Could not collect processor details: $($_.Exception.Message)" }

# 5. Physical Memory Modules & Slots
try {
    $memArray = Get-CimInstance Win32_PhysicalMemoryArray | Select-Object -First 1
    $modules = @(Get-CimInstance Win32_PhysicalMemory | ForEach-Object {
        $item = [ordered]@{
            CapacityGB              = [math]::Round($_.Capacity / 1GB, 2)
            Manufacturer            = ($_.Manufacturer -as [string]).Trim()
            PartNumber              = ($_.PartNumber -as [string]).Trim()
            SpeedMHz                = $_.Speed
            ConfiguredClockSpeedMHz = $_.ConfiguredClockSpeed
            FormFactorCode          = $_.FormFactor
            MemoryType              = Get-MemoryTypeLabel $_.SMBIOSMemoryType
            MemoryTypeCode          = $_.SMBIOSMemoryType
            DeviceLocator           = $_.DeviceLocator
            BankLabel               = $_.BankLabel
        }
        if ($IncludeIdentifiers) { $item.SerialNumber = $_.SerialNumber }
        [pscustomobject]$item
    })
    $report.MemoryModules = $modules
    $totalRamGB = ($modules | Measure-Object -Property CapacityGB -Sum).Sum
    $totalSlots = if ($memArray) { $memArray.MemoryDevices } else { $null }
    $report.MemorySummary = [ordered]@{
        TotalInstalledGB = [math]::Round($totalRamGB, 2)
        ModulesInstalled = $modules.Count
        TotalSlots       = $totalSlots
    }
    if ($modules.Count -eq 1 -and $totalSlots -ge 2) {
        Add-RedFlag "Single-channel RAM detected (1 of $totalSlots slots populated). Dual-channel performance may be reduced."
    }
} catch { Add-Note "Could not collect memory module details: $($_.Exception.Message)" }

# 6. Graphics (use registry qwMemorySize to avoid 4 GB uint32 WMI cap)
try {
    $regVramMap = @{}
    $videoRegBase = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
    if (Test-Path $videoRegBase) {
        Get-ChildItem $videoRegBase -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' } | ForEach-Object {
            $props = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
            if ($props.'DriverDesc' -and $props.'HardwareInformation.qwMemorySize') {
                $regVramMap[$props.'DriverDesc'] = [math]::Round([uint64]$props.'HardwareInformation.qwMemorySize' / 1GB, 2)
            }
        }
    }

    $report.Graphics = @(Get-CimInstance Win32_VideoController | ForEach-Object {
        $vramGB = if ($regVramMap.ContainsKey($_.Name)) {
            $regVramMap[$_.Name]
        } elseif ($_.AdapterRAM) {
            [math]::Round($_.AdapterRAM / 1GB, 2)
        } else {
            $null
        }
        if ($_.Name -match 'Microsoft Basic Display Adapter') {
            Add-RedFlag "GPU is running on Microsoft Basic Display Adapter (missing or uninstalled GPU driver)."
        }
        [ordered]@{
            Name              = $_.Name
            DriverVersion     = $_.DriverVersion
            VideoProcessor    = $_.VideoProcessor
            AdapterRAM_GB     = $vramGB
            CurrentResolution = if ($_.CurrentHorizontalResolution) {
                "$($_.CurrentHorizontalResolution)x$($_.CurrentVerticalResolution)"
            } else { $null }
            RefreshRateHz     = $_.CurrentRefreshRate
            Status            = $_.Status
        }
    })
} catch { Add-Note "Could not collect graphics details: $($_.Exception.Message)" }

# 7. Physical Disks & SMART / Storage Reliability Counters
try {
    $physical = @(Get-PhysicalDisk)
    $report.Disks = @($physical | ForEach-Object {
        $rel = $null
        try { $rel = $_ | Get-StorageReliabilityCounter -ErrorAction Stop } catch { $rel = $null }

        $sizeGB = [math]::Round($_.Size / 1GB, 2)
        $powerOnHours = if ($rel -and $null -ne $rel.PowerOnHours) { $rel.PowerOnHours } else { $null }
        $wear = if ($rel -and $null -ne $rel.Wear) { $rel.Wear } else { $null }
        $temp = if ($rel -and $null -ne $rel.Temperature) { $rel.Temperature } else { $null }

        if ("$($_.HealthStatus)" -ne 'Healthy') {
            Add-RedFlag "Disk '$($_.FriendlyName)' HealthStatus is '$($_.HealthStatus)'."
        }
        if ($null -ne $powerOnHours -and $powerOnHours -gt 50) {
            Add-RedFlag "Disk '$($_.FriendlyName)' has $powerOnHours power-on hours (verify if sold as brand new)."
        }
        if ($null -ne $wear -and $wear -gt 10) {
            Add-RedFlag "Disk '$($_.FriendlyName)' shows $wear% wear."
        }

        $d = [ordered]@{
            FriendlyName      = $_.FriendlyName
            Manufacturer      = $_.Manufacturer
            Model             = $_.Model
            MediaType         = "$($_.MediaType)"
            BusType           = "$($_.BusType)"
            SizeGB            = $sizeGB
            HealthStatus      = "$($_.HealthStatus)"
            OperationalStatus = ($_.OperationalStatus -join ',')
            FirmwareVersion   = $_.FirmwareVersion
            PhysicalLocation  = $_.PhysicalLocation
            PowerOnHours      = $powerOnHours
            WearPercent       = $wear
            TemperatureC      = $temp
            ReadErrorsTotal   = if ($rel) { $rel.ReadErrorsTotal } else { $null }
            WriteErrorsTotal  = if ($rel) { $rel.WriteErrorsTotal } else { $null }
        }
        if ($IncludeIdentifiers) { $d.SerialNumber = $_.SerialNumber }
        [pscustomobject]$d
    })
} catch {
    Add-Note "Get-PhysicalDisk unavailable ($($_.Exception.Message)); falling back to Win32_DiskDrive."
    try {
        $report.Disks = @(Get-CimInstance Win32_DiskDrive | ForEach-Object {
            $d = [ordered]@{
                Model            = $_.Model
                InterfaceType    = $_.InterfaceType
                MediaType        = $_.MediaType
                SizeGB           = [math]::Round($_.Size / 1GB, 2)
                FirmwareRevision = $_.FirmwareRevision
                Status           = $_.Status
            }
            if ($IncludeIdentifiers) { $d.SerialNumber = $_.SerialNumber }
            [pscustomobject]$d
        })
    } catch { Add-Note "Could not collect disk details: $($_.Exception.Message)" }
}

# 8. Partitions
try {
    $report.Partitions = @(Get-Disk | ForEach-Object {
        $disk = $_
        Get-Partition -DiskNumber $disk.Number | ForEach-Object {
            [ordered]@{
                DiskNumber      = $disk.Number
                DiskModel       = $disk.FriendlyName
                PartitionNumber = $_.PartitionNumber
                DriveLetter     = $_.DriveLetter
                Type            = "$($_.Type)"
                GptType         = $_.GptType
                SizeGB          = [math]::Round($_.Size / 1GB, 3)
                IsBoot          = $_.IsBoot
                IsSystem        = $_.IsSystem
                IsHidden        = $_.IsHidden
                OffsetGB        = [math]::Round($_.Offset / 1GB, 3)
            }
        }
    })
} catch { Add-Note "Could not collect partition layout: $($_.Exception.Message)" }

# 9. Volumes
try {
    $report.Volumes = @(Get-Volume | ForEach-Object {
        [ordered]@{
            DriveLetter        = $_.DriveLetter
            FileSystemLabel    = $_.FileSystemLabel
            FileSystem         = "$($_.FileSystem)"
            DriveType          = "$($_.DriveType)"
            HealthStatus       = "$($_.HealthStatus)"
            SizeGB             = [math]::Round($_.Size / 1GB, 2)
            FreeGB             = [math]::Round($_.SizeRemaining / 1GB, 2)
            AllocationUnitSize = $_.AllocationUnitSize
        }
    })
} catch { Add-Note "Could not collect volume details: $($_.Exception.Message)" }

# 10. BitLocker / Encryption Status (best-effort without admin)
try {
    $report.BitLocker = @(Get-BitLockerVolume | ForEach-Object {
        [ordered]@{
            MountPoint       = $_.MountPoint
            ProtectionStatus = "$($_.ProtectionStatus)"
            VolumeStatus     = "$($_.VolumeStatus)"
            EncryptionMethod = "$($_.EncryptionMethod)"
        }
    })
} catch { Add-Note "BitLocker status unavailable (may require Administrator or BitLocker module)." }

# 11. Network Adapters (MAC omitted unless -IncludeIdentifiers)
try {
    $report.NetworkAdapters = @(Get-NetAdapter -Physical | ForEach-Object {
        $n = [ordered]@{
            Name                 = $_.Name
            InterfaceDescription = $_.InterfaceDescription
            Status               = "$($_.Status)"
            LinkSpeed            = "$($_.LinkSpeed)"
            MediaType            = "$($_.MediaType)"
            DriverInformation    = $_.DriverInformation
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
                Name         = $_.Name
                Manufacturer = $_.Manufacturer
                AdapterType  = $_.AdapterType
                NetEnabled   = $_.NetEnabled
                Speed        = $_.Speed
            }
        })
    } catch { Add-Note "Could not collect network adapter details: $($_.Exception.Message)" }
}

# 12. Battery + WMI Battery Health (Design vs Full Charge Capacity & Cycle Count)
try {
    $wmiBat = @(Get-CimInstance Win32_Battery)
    $staticList = @()
    $fullList = @()
    $cycleList = @()
    try { $staticList = @(Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData) } catch {}
    try { $fullList = @(Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity) } catch {}
    try { $cycleList = @(Get-CimInstance -Namespace root\wmi -ClassName BatteryCycleCount) } catch {}

    $idx = 0
    $report.Batteries = @($wmiBat | ForEach-Object {
        $design = if ($idx -lt $staticList.Count) { $staticList[$idx].DesignedCapacity } else { $null }
        $full = if ($idx -lt $fullList.Count) { $fullList[$idx].FullChargedCapacity } else { $null }
        $cycles = if ($idx -lt $cycleList.Count) { $cycleList[$idx].CycleCount } else { $null }
        $healthPct = if ($design -and $full -and $design -gt 0) {
            [math]::Round(($full / $design) * 100, 1)
        } else { $null }

        if ($null -ne $healthPct -and $healthPct -lt 90) {
            Add-RedFlag "Battery '$($_.Name)' health is $healthPct% (Design: $design mWh, Full: $full mWh)."
        }
        if ($null -ne $cycles -and $cycles -gt 20) {
            Add-RedFlag "Battery '$($_.Name)' has $cycles charge cycles (verify if sold as brand new)."
        }

        $idx++
        [ordered]@{
            Name                            = $_.Name
            Manufacturer                    = $_.Manufacturer
            Chemistry                       = $_.Chemistry
            DesignVoltage                   = $_.DesignVoltage
            DesignedCapacity_mWh            = $design
            FullChargedCapacity_mWh         = $full
            HealthPercent                   = $healthPct
            CycleCount                      = $cycles
            EstimatedChargeRemainingPercent = $_.EstimatedChargeRemaining
            BatteryStatus                   = $_.BatteryStatus
            Status                          = $_.Status
        }
    })
} catch { Add-Note "Could not collect battery details: $($_.Exception.Message)" }

# 13. BIOS
try {
    $bios = Get-CimInstance Win32_BIOS
    $report.Bios = [ordered]@{
        Manufacturer      = $bios.Manufacturer
        SMBIOSBIOSVersion = $bios.SMBIOSBIOSVersion
        ReleaseDate       = Format-IsoDate $bios.ReleaseDate
        Version           = $bios.Version
    }
    if ($IncludeIdentifiers) {
        $report.Bios.SerialNumber = $bios.SerialNumber
    }
} catch { Add-Note "Could not collect BIOS details: $($_.Exception.Message)" }

# 14. Secure Boot
try {
    $secureBoot = Confirm-SecureBootUEFI
    $report.SecureBoot = $secureBoot
    if ($secureBoot -eq $false) {
        Add-RedFlag "Secure Boot is disabled."
    }
} catch {
    $report.SecureBoot = "Unavailable (legacy boot, permissions, or unsupported firmware)"
}

# 15. TPM
try {
    $tpm = Get-Tpm
    if ($null -eq $tpm -or $null -eq $tpm.TpmPresent) {
        $report.TPM = "Unavailable (requires Administrator or unsupported)"
    } else {
        $report.TPM = [ordered]@{
            TpmPresent          = $tpm.TpmPresent
            TpmReady            = $tpm.TpmReady
            TpmEnabled          = $tpm.TpmEnabled
            TpmActivated        = $tpm.TpmActivated
            ManufacturerIdTxt   = $tpm.ManufacturerIdTxt
            ManufacturerVersion = $tpm.ManufacturerVersion
        }
        if (-not $tpm.TpmPresent -or -not $tpm.TpmReady) {
            Add-RedFlag "TPM is missing or not ready (Present=$($tpm.TpmPresent), Ready=$($tpm.TpmReady))."
        }
    }
} catch { $report.TPM = "Unavailable" }

# 16. Virtualization (reuse already-collected System and Processor data)
try {
    $firstCpu = $rawCpu | Select-Object -First 1
    $report.Virtualization = [ordered]@{
        HypervisorPresent             = if ($rawCs) { $rawCs.HypervisorPresent } else { $null }
        VirtualizationFirmwareEnabled = if ($firstCpu) { $firstCpu.VirtualizationFirmwareEnabled } else { $null }
        SLAT                          = if ($firstCpu) { $firstCpu.SecondLevelAddressTranslationExtensions } else { $null }
    }
} catch { Add-Note "Could not collect virtualization details: $($_.Exception.Message)" }

# 17. Recent Hotfixes
try {
    $report.HotFixes = @(Get-HotFix | Sort-Object InstalledOn -Descending | Select-Object -First 10 | ForEach-Object {
        [ordered]@{
            HotFixID    = $_.HotFixID
            InstalledOn = Format-IsoDate $_.InstalledOn
            Description = $_.Description
        }
    })
} catch { Add-Note "Could not collect hotfix information: $($_.Exception.Message)" }

# 18. Battery Report HTML (run BEFORE writing JSON/TXT so any notes are included)
$batteryHtmlPath = Join-Path $reportDir 'Battery-Report.html'
try {
    if ($report.Batteries.Count -gt 0) {
        & powercfg.exe /batteryreport /output $batteryHtmlPath 2>$null | Out-Null
        if (-not (Test-Path $batteryHtmlPath)) { Add-Note "Battery report could not be generated." }
    }
} catch { Add-Note "Battery report unavailable: $($_.Exception.Message)" }

# Write JSON
$jsonPath = Join-Path $reportDir 'PC-Audit.json'
$report | ConvertTo-Json -Depth 8 | Set-Content -Path $jsonPath -Encoding UTF8

# Write readable text report
$txtPath = Join-Path $reportDir 'PC-Audit.txt'
$lines = New-Object System.Collections.Generic.List[string]
$lines.Add("AJNETWORKS PC AUDIT")
$lines.Add("Generated: $($report.GeneratedAt)")
$lines.Add("Computer:  $computer")
$lines.Add("Identifiers included: $IncludeIdentifiers")
$lines.Add("")
foreach ($section in @('RedFlags','System','OperatingSystem','WindowsActivation','Processor','MemorySummary','MemoryModules','Graphics','Disks','Partitions','Volumes','BitLocker','NetworkAdapters','Batteries','Bios','SecureBoot','TPM','Virtualization','HotFixes','Notes')) {
    $lines.Add("=== $section ===")
    $value = $report[$section]
    if ($null -eq $value -or ($value -is [array] -and $value.Count -eq 0)) {
        $lines.Add("(None)")
    } elseif ($value -is [System.Collections.IDictionary]) {
        $lines.Add(([pscustomobject]$value | Format-List * | Out-String).TrimEnd())
    } else {
        $lines.Add(($value | Format-List * | Out-String).TrimEnd())
    }
    $lines.Add("")
}
$lines | Set-Content -Path $txtPath -Encoding UTF8

# ==========================================
# INSTANT CONSOLE TRUTH-CHECK SUMMARY
# ==========================================
Write-Host "`n--- INSTANT SPEC & TRUTH CHECK ---" -ForegroundColor White

if ($report.System) {
    Write-Host ("Model:      {0} {1}" -f $report.System.Manufacturer, $report.System.Model)
}
if ($report.Bios) {
    Write-Host ("BIOS:       {0} (Release: {1})" -f $report.Bios.SMBIOSBIOSVersion, $report.Bios.ReleaseDate)
}
foreach ($cpu in $report.Processor) {
    Write-Host ("CPU:        {0} ({1}C/{2}T, Max {3} MHz)" -f $cpu.Name, $cpu.Cores, $cpu.LogicalProcessors, $cpu.MaxClockSpeedMHz)
}
if ($report.MemorySummary) {
    $ramDetails = ($report.MemoryModules | ForEach-Object {
        "{0}GB {1}@{2}MHz" -f $_.CapacityGB, $_.MemoryType, $_.SpeedMHz
    }) -join ' + '
    $slotsText = if ($report.MemorySummary.TotalSlots) { "$($report.MemorySummary.ModulesInstalled)/$($report.MemorySummary.TotalSlots) slots" } else { "$($report.MemorySummary.ModulesInstalled) stick(s)" }
    Write-Host ("RAM:        {0} GB ({1}: {2})" -f $report.MemorySummary.TotalInstalledGB, $slotsText, $ramDetails)
}
foreach ($gpu in $report.Graphics) {
    $vramText = if ($null -ne $gpu.AdapterRAM_GB) { "$($gpu.AdapterRAM_GB) GB VRAM" } else { "VRAM N/A" }
    $dispText = if ($gpu.CurrentResolution) { "$($gpu.CurrentResolution) @ $($gpu.RefreshRateHz) Hz" } else { "No active display" }
    Write-Host ("GPU:        {0} ({1}, {2})" -f $gpu.Name, $vramText, $dispText)
}
foreach ($disk in $report.Disks) {
    $poh = if ($null -ne $disk.PowerOnHours) { "$($disk.PowerOnHours)h POH" } else { "POH N/A" }
    $wear = if ($null -ne $disk.WearPercent) { "$($disk.WearPercent)% wear" } else { "" }
    $extra = @($poh, $wear) | Where-Object { $_ -ne "" }
    $diskName = if ($disk.FriendlyName) { $disk.FriendlyName } else { $disk.Model }
    Write-Host ("Disk:       {0} | {1} {2} | {3} GB | {4} ({5})" -f $diskName, $disk.BusType, $disk.MediaType, $disk.SizeGB, $disk.HealthStatus, ($extra -join ', '))
}
foreach ($bat in $report.Batteries) {
    $health = if ($null -ne $bat.HealthPercent) { "$($bat.HealthPercent)% health ($($bat.FullChargedCapacity_mWh)/$($bat.DesignedCapacity_mWh) mWh)" } else { "Health N/A" }
    $cyc = if ($null -ne $bat.CycleCount) { ", $($bat.CycleCount) cycles" } else { "" }
    Write-Host ("Battery:    {0} - {1}{2}" -f $bat.Name, $health, $cyc)
}
if ($report.OperatingSystem) {
    $act = if ($report.WindowsActivation) { $report.WindowsActivation.LicenseStatus } else { "Unknown" }
    Write-Host ("Windows:    {0} {1} (Build {2}.{3}) | {4}" -f $report.OperatingSystem.Caption, $report.OperatingSystem.DisplayVersion, $report.OperatingSystem.CurrentBuild, $report.OperatingSystem.UBR, $act)
    Write-Host ("OS Install: {0}" -f $report.OperatingSystem.InstallDate)
}
$tpmReady = if ($report.TPM -is [hashtable] -or $report.TPM -is [System.Collections.Specialized.OrderedDictionary]) { $report.TPM.TpmReady } else { $report.TPM }
Write-Host ("Security:   SecureBoot=$($report.SecureBoot) | TPM Ready=$tpmReady")

if ($report.RedFlags.Count -gt 0) {
    Write-Host "`n--- RED FLAGS / VERIFY BEFORE BUYING ---" -ForegroundColor Red
    foreach ($flag in $report.RedFlags) {
        Write-Host ("  [!] {0}" -f $flag) -ForegroundColor Yellow
    }
} else {
    Write-Host "`nNo obvious red flags detected." -ForegroundColor Green
}

Write-Host "`nAudit complete." -ForegroundColor Green
Write-Host "Report folder: $reportDir" -ForegroundColor Cyan
Write-Host "Text report:   $txtPath"
Write-Host "JSON report:   $jsonPath"
if (Test-Path $batteryHtmlPath) {
    Write-Host "Battery:       $batteryHtmlPath"
}
Write-Host "`nReview before sharing. Use -IncludeIdentifiers only when you intentionally need serial/MAC identifiers." -ForegroundColor Yellow

if ($PauseOnExit) {
    Write-Host ""
    Read-Host "Press Enter to close"
}
