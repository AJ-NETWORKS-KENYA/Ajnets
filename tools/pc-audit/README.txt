AJNETWORKS PC AUDIT — QUICK START

Purpose
-------
A read-only Windows PowerShell 5.1 inventory script designed as an instant
"source of truth" check for a computer's real hardware, OS, Windows activation,
storage SMART/power-on hours, memory modules, GPU VRAM, display refresh rate,
battery health/cycles, BIOS, Secure Boot, TPM, and virtualization.

Easiest Run (Any Windows 10/11 PC, no setup required)
---------------------------------------------------
1. Extract the ZIP (or copy the folder onto a USB drive).
2. Double-click Run-PC-Audit.cmd.

PowerShell Run (Optional)
-------------------------
1. Open Windows PowerShell (Administrator is not normally required).
2. Change to the folder containing the script.
3. Run:

   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\AJNETWORKS-PC-Audit.ps1

Reports are saved under Desktop\PC-Audits\<COMPUTER>-<timestamp>\

Optional serial/MAC identifiers
--------------------------------
By default the report omits BIOS serial number, disk serial numbers and MAC
addresses. Only include them when you intentionally need them:

   .\AJNETWORKS-PC-Audit.ps1 -IncludeIdentifiers

Save elsewhere
--------------
   .\AJNETWORKS-PC-Audit.ps1 -OutputDirectory "D:\PC-Audits"

What this script does NOT prove
-------------------------------
- It does not authenticate that components are genuine.
- It does not benchmark CPU, GPU, SSD or RAM performance.
- It does not detect all malware or modified firmware.
- Windows/CIM/firmware data can be missing, stale or misreported.
- Always cross-check BIOS/UEFI, physical labels, manufacturer serial lookup,
  and run independent benchmarks/diagnostics if something looks off.

Safety
------
The script is read-only apart from creating its report folder/files and asking
Windows powercfg to generate a battery report. It does not partition disks,
format drives, install software, change security settings or activate Windows.

Before sharing reports publicly, inspect them for personal information.
The default report excludes serial numbers and MAC addresses, but still
contains device model, hostname and other system details.
