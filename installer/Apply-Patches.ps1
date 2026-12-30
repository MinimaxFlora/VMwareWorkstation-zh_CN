<#
.SYNOPSIS
    Apply or restore the per-build Virtual Network Editor patches.
.DESCRIPTION
    A component is patched only when its current SHA256 equals the pinned
    original hash for this exact build and the byte pattern is unique.
    Any mismatch skips that component instead of blind-patching another
    build. Originals are backed up before patching and restored on
    uninstall before the official uninstaller runs.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Apply', 'Restore')]
    [string]$Mode,
    [Parameter(Mandatory = $true)]
    [string]$InstallDir,
    [Parameter(Mandatory = $true)]
    [string]$BackupDir,
    [Parameter(Mandatory = $true)]
    [string]$ConfigPath
)

$ErrorActionPreference = 'Stop'

# A silent install hides console output, so keep a log beside the backups.
New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
Start-Transcript -LiteralPath (Join-Path $BackupDir 'patch.log') -Force | Out-Null

function Get-Sha256 {
    param([string]$Path)
    # Get-FileHash is missing in the 32-bit PowerShell NSIS launches.
    $stream = [System.IO.File]::Open($Path, 'Open', 'Read', 'ReadWrite, Delete')
    try {
        $sha = [System.Security.Cryptography.SHA256]::Create()
        try { $hash = $sha.ComputeHash($stream) } finally { $sha.Dispose() }
    }
    finally { $stream.Dispose() }
    return ([BitConverter]::ToString($hash) -replace '-', '').ToLowerInvariant()
}

function Read-FileContent {
    param([string]$Path)
    $stream = [System.IO.File]::Open($Path, 'Open', 'Read', 'ReadWrite, Delete')
    try {
        $memory = [System.IO.MemoryStream]::new()
        try { $stream.CopyTo($memory); return $memory.ToArray() }
        finally { $memory.Dispose() }
    }
    finally { $stream.Dispose() }
}

function ConvertFrom-Hex {
    param([string]$Hex)
    $bytes = [byte[]]::new($Hex.Length / 2)
    for ($i = 0; $i -lt $bytes.Length; $i++) {
        $bytes[$i] = [Convert]::ToByte($Hex.Substring($i * 2, 2), 16)
    }
    return $bytes
}

function Find-PatternOffset {
    param([byte[]]$Data, [byte[]]$Pattern)
    $offsets = [System.Collections.Generic.List[int]]::new()
    for ($i = 0; $i -le $Data.Length - $Pattern.Length; $i++) {
        if ($Data[$i] -ne $Pattern[0]) { continue }
        $matched = $true
        for ($j = 1; $j -lt $Pattern.Length; $j++) {
            if ($Data[$i + $j] -ne $Pattern[$j]) { $matched = $false; break }
        }
        if ($matched) { $offsets.Add($i) }
    }
    return $offsets
}

function Test-BytesAt {
    param([byte[]]$Data, [int]$Offset, [byte[]]$Expected)
    if ($Offset -lt 0 -or $Offset + $Expected.Length -gt $Data.Length) { return $false }
    for ($i = 0; $i -lt $Expected.Length; $i++) {
        if ($Data[$Offset + $i] -ne $Expected[$i]) { return $false }
    }
    return $true
}


function Write-FileContent {
    param([string]$Path, [byte[]]$Data)
    try {
        [System.IO.File]::WriteAllBytes($Path, $Data)
        return
    }
    catch [System.IO.IOException] {
        # Windows allows renaming a loaded DLL even when writing it is denied.
        $oldPath = "$Path.old-$([Guid]::NewGuid().ToString('N'))"
        [System.IO.File]::Move($Path, $oldPath)
        try {
            [System.IO.File]::WriteAllBytes($Path, $Data)
        }
        catch {
            [System.IO.File]::Move($oldPath, $Path)
            throw
        }
        try { Remove-Item -LiteralPath $oldPath -Force -ErrorAction Stop }
        catch { Write-Output "Old file $oldPath remains until reboot." }
    }
}

$script:stoppedServices = @()
function Stop-VmwareServiceGroup {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()
    if ($env:OS -ne 'Windows_NT') { return }
    if (-not $PSCmdlet.ShouldProcess('VMware services', 'Stop')) { return }
    foreach ($name in @('VMAuthdService', 'VMUSBArbService', 'VMware NAT Service', 'VMnetDHCP')) {
        $service = Get-Service -Name $name -ErrorAction SilentlyContinue
        if ($service -and $service.Status -eq 'Running') {
            Stop-Service -Name $name -Force -ErrorAction SilentlyContinue
            $script:stoppedServices += $name
            Write-Output "Stopped service $name."
        }
    }
    foreach ($process in @('vmware-tray', 'vmware-authd', 'vmnetcfg')) {
        Stop-Process -Name $process -Force -ErrorAction SilentlyContinue
    }
    Start-Sleep -Milliseconds 800
}

function Start-VmwareServiceGroup {
    [CmdletBinding(SupportsShouldProcess = $true)]
    param()
    if (-not $PSCmdlet.ShouldProcess('VMware services', 'Start')) { return }
    foreach ($name in $script:stoppedServices) {
        Start-Service -Name $name -ErrorAction SilentlyContinue
        Write-Output "Restarted service $name."
    }
}

$config = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
$components = @($config.vmwarebase, $config.vmnetcfg)
$skipped = 0
Stop-VmwareServiceGroup

foreach ($component in $components) {
  try {
    $target = Join-Path $InstallDir $component.fileName
    $backup = Join-Path $BackupDir "$($component.fileName).orig"
    if ($Mode -eq 'Restore') {
        if (-not (Test-Path -LiteralPath $backup)) {
            Write-Output "No backup for $($component.fileName); nothing to restore."
            continue
        }
        Write-FileContent -Path $target -Data (Read-FileContent -Path $backup)
        if ((Get-Sha256 -Path $target) -ne $component.originalSha256) {
            Write-Warning "Restored $($component.fileName) hash does not match the pinned original."
            $skipped++
        }
        else {
            Write-Output "Restored original $($component.fileName)."
        }
        continue
    }

    if (-not (Test-Path -LiteralPath $target)) {
        Write-Warning "$($component.fileName) not found in $InstallDir; patch skipped."
        $skipped++
        continue
    }
    $currentHash = Get-Sha256 -Path $target
    if ($currentHash -eq $component.patchedSha256) {
        Write-Output "$($component.fileName) is already patched."
        continue
    }
    # The hash gate is what keeps one build's offsets off another build.
    if ($currentHash -ne $component.originalSha256) {
        Write-Warning "$($component.fileName) hash $currentHash does not match this build's pinned original; patch skipped."
        $skipped++
        continue
    }

    New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
    if (-not (Test-Path -LiteralPath $backup)) {
        Write-FileContent -Path $backup -Data (Read-FileContent -Path $target)
    }
    $data = Read-FileContent -Path $target
    if ($component.fileName -eq 'vmwarebase.dll') {
        $pattern = ConvertFrom-Hex -Hex $component.contextPattern
        $offsets = Find-PatternOffset -Data $data -Pattern $pattern
        if ($offsets.Count -ne 1 -or $offsets[0] -ne [int]$component.contextOffset) {
            Write-Warning "vmwarebase.dll patch pattern is not unique at the pinned offset; patch skipped."
            $skipped++
            continue
        }
        $originalBytes = ConvertFrom-Hex -Hex $component.originalBytes
        if (-not (Test-BytesAt -Data $data -Offset ([int]$component.offset) -Expected $originalBytes)) {
            Write-Warning 'vmwarebase.dll bytes at the patch offset differ; patch skipped.'
            $skipped++
            continue
        }
        $patchBytes = ConvertFrom-Hex -Hex $component.patchBytes
        [Array]::Copy($patchBytes, 0, $data, [int]$component.offset, $patchBytes.Length)
    }
    else {
        $titleFrom = [System.Text.Encoding]::Unicode.GetBytes($component.titleFrom)
        $titleTo = [System.Text.Encoding]::Unicode.GetBytes($component.titleTo)
        $valid = $true
        foreach ($offset in $component.titleOffsets) {
            if (-not (Test-BytesAt -Data $data -Offset ([int]$offset) -Expected $titleFrom)) {
                $valid = $false
            }
        }
        if (-not $valid) {
            Write-Warning 'vmnetcfg.exe dialog titles differ from this build; patch skipped.'
            $skipped++
            continue
        }
        # Keeping the dialog size avoids shifting every following resource offset.
        foreach ($offset in $component.titleOffsets) {
            $segmentLength = [int]$component.dialogResourceSize - 30
            $segment = [byte[]]::new($segmentLength)
            [Array]::Copy($data, [int]$offset, $segment, 0, $segmentLength)
            $patchedSegment = [byte[]]::new($segmentLength)
            [Array]::Copy($titleTo, 0, $patchedSegment, 0, $titleTo.Length)
            [Array]::Copy($segment, $titleFrom.Length, $patchedSegment, $titleTo.Length, $segmentLength - $titleFrom.Length)
            [Array]::Copy($patchedSegment, 0, $data, [int]$offset, $segmentLength)
        }
    }

    Write-FileContent -Path $target -Data $data
    if ((Get-Sha256 -Path $target) -ne $component.patchedSha256) {
        Write-FileContent -Path $target -Data (Read-FileContent -Path $backup)
        Write-Warning "$($component.fileName) patched hash mismatch; original restored and patch skipped."
        $skipped++
        continue
    }
    Write-Output "Patched $($component.fileName) (SHA256 $($component.patchedSha256))."
  }
  catch {
    Write-Warning "$($component.fileName) patch failed: $($_.Exception.Message)"
    $skipped++
  }
}

Start-VmwareServiceGroup
Stop-Transcript | Out-Null
if ($skipped -gt 0) { exit 2 }
exit 0
