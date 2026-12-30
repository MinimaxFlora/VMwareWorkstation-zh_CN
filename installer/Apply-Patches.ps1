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

function Get-Sha256 {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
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

$config = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json
$components = @($config.vmwarebase, $config.vmnetcfg)
$skipped = 0

foreach ($component in $components) {
    $target = Join-Path $InstallDir $component.fileName
    $backup = Join-Path $BackupDir "$($component.fileName).orig"
    if ($Mode -eq 'Restore') {
        if (-not (Test-Path -LiteralPath $backup)) {
            Write-Output "No backup for $($component.fileName); nothing to restore."
            continue
        }
        Copy-Item -LiteralPath $backup -Destination $target -Force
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
        Copy-Item -LiteralPath $target -Destination $backup
    }
    $data = [System.IO.File]::ReadAllBytes($target)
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

    [System.IO.File]::WriteAllBytes($target, $data)
    if ((Get-Sha256 -Path $target) -ne $component.patchedSha256) {
        Copy-Item -LiteralPath $backup -Destination $target -Force
        Write-Warning "$($component.fileName) patched hash mismatch; original restored and patch skipped."
        $skipped++
        continue
    }
    Write-Output "Patched $($component.fileName) (SHA256 $($component.patchedSha256))."
}

if ($skipped -gt 0) { exit 2 }
exit 0
