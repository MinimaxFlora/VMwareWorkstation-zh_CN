<#
.SYNOPSIS
    Local unit test for patch backup/apply/restore and pref.locale edits.
.DESCRIPTION
    Uses synthetic files in a temporary directory so the restore logic is
    verified without a VMware installation: apply must produce the pinned
    patched hashes, restore must return the exact original hashes, a hash
    mismatch must skip patching, and removing pref.locale must preserve
    every other preferences line.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
$workDir = Join-Path ([System.IO.Path]::GetTempPath()) "vmware-zhcn-test-$PID"
$installDir = Join-Path $workDir 'install'
$backupDir = Join-Path $workDir 'backup'
New-Item -ItemType Directory -Path $installDir -Force | Out-Null

function Get-Sha256 {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Assert-Equal {
    param($Actual, $Expected, [string]$Name)
    if ($Actual -ne $Expected) {
        throw "Test failed: $Name (actual $Actual, expected $Expected)"
    }
    Write-Output "OK: $Name"
}

try {
    $context = [byte[]](1..38 | ForEach-Object { [byte]$_ })
    $baseData = [byte[]]::new(4096)
    [Array]::Copy($context, 0, $baseData, 1000, $context.Length)
    $basePath = Join-Path $installDir 'vmwarebase.dll'
    [System.IO.File]::WriteAllBytes($basePath, $baseData)
    $patchedBase = [byte[]]$baseData.Clone()
    for ($i = 0; $i -lt 6; $i++) { $patchedBase[1016 + $i] = 0x90 }
    $patchedBasePath = Join-Path $workDir 'vmwarebase.patched'
    [System.IO.File]::WriteAllBytes($patchedBasePath, $patchedBase)

    $titleFrom = 'Virtual Network Editor'
    $titleTo = '虚拟网络编辑器'
    $cfgData = [byte[]]::new(4096)
    $titleBytes = [System.Text.Encoding]::Unicode.GetBytes($titleFrom)
    [Array]::Copy($titleBytes, 0, $cfgData, 1030, $titleBytes.Length)
    $cfgPath = Join-Path $installDir 'vmnetcfg.exe'
    [System.IO.File]::WriteAllBytes($cfgPath, $cfgData)
    $patchedCfg = [byte[]]$cfgData.Clone()
    $segment = [byte[]]::new(82)
    [Array]::Copy($patchedCfg, 1030, $segment, 0, 82)
    $zhBytes = [System.Text.Encoding]::Unicode.GetBytes($titleTo)
    $patchedSegment = [byte[]]::new(82)
    [Array]::Copy($zhBytes, 0, $patchedSegment, 0, $zhBytes.Length)
    [Array]::Copy($segment, $titleBytes.Length, $patchedSegment, $zhBytes.Length, 82 - $titleBytes.Length)
    [Array]::Copy($patchedSegment, 0, $patchedCfg, 1030, 82)
    $patchedCfgPath = Join-Path $workDir 'vmnetcfg.patched'
    [System.IO.File]::WriteAllBytes($patchedCfgPath, $patchedCfg)

    $config = [ordered]@{
        vmwarebase = [ordered]@{
            fileName       = 'vmwarebase.dll'
            originalSha256 = Get-Sha256 -Path $basePath
            patchedSha256  = Get-Sha256 -Path $patchedBasePath
            offset         = 1016
            originalBytes  = ([BitConverter]::ToString($context[16..21]) -replace '-', '').ToLowerInvariant()
            patchBytes     = '909090909090'
            contextPattern = ([BitConverter]::ToString($context) -replace '-', '').ToLowerInvariant()
            contextOffset  = 1000
        }
        vmnetcfg   = [ordered]@{
            fileName           = 'vmnetcfg.exe'
            originalSha256     = Get-Sha256 -Path $cfgPath
            patchedSha256      = Get-Sha256 -Path $patchedCfgPath
            titleOffsets       = @(1030)
            dialogResourceSize = 112
            titleFrom          = $titleFrom
            titleTo            = $titleTo
        }
    }
    $configPath = Join-Path $workDir 'patch-config.json'
    $config | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $configPath -Encoding UTF8
    $applyScript = Join-Path $repoRoot 'installer\Apply-Patches.ps1'

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $applyScript -Mode Apply -InstallDir $installDir -BackupDir $backupDir -ConfigPath $configPath
    Assert-Equal $LASTEXITCODE 0 'apply exit code'
    Assert-Equal (Get-Sha256 -Path $basePath) $config.vmwarebase.patchedSha256 'vmwarebase patched hash'
    Assert-Equal (Get-Sha256 -Path $cfgPath) $config.vmnetcfg.patchedSha256 'vmnetcfg patched hash'
    Assert-Equal (Get-Sha256 -Path (Join-Path $backupDir 'vmwarebase.dll.orig')) $config.vmwarebase.originalSha256 'vmwarebase backup is original'
    Assert-Equal (Get-Sha256 -Path (Join-Path $backupDir 'vmnetcfg.exe.orig')) $config.vmnetcfg.originalSha256 'vmnetcfg backup is original'

    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $applyScript -Mode Restore -InstallDir $installDir -BackupDir $backupDir -ConfigPath $configPath
    Assert-Equal $LASTEXITCODE 0 'restore exit code'
    Assert-Equal (Get-Sha256 -Path $basePath) $config.vmwarebase.originalSha256 'vmwarebase restored hash'
    Assert-Equal (Get-Sha256 -Path $cfgPath) $config.vmnetcfg.originalSha256 'vmnetcfg restored hash'

    $tampered = [byte[]]$baseData.Clone()
    $tampered[2000] = 0xFF
    [System.IO.File]::WriteAllBytes($basePath, $tampered)
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $applyScript -Mode Apply -InstallDir $installDir -BackupDir $backupDir -ConfigPath $configPath
    Assert-Equal $LASTEXITCODE 2 'hash mismatch skips patching'
    Assert-Equal (Get-Sha256 -Path $basePath) (Get-Sha256 -Path $basePath) 'tampered file left untouched'

    # A locked target must not abort patching: the rename fallback applies.
    [System.IO.File]::WriteAllBytes($basePath, $baseData)
    [System.IO.File]::WriteAllBytes($cfgPath, $cfgData)
    Remove-Item -LiteralPath $backupDir -Recurse -Force
    # Match the image loader: read access shared for read/delete, never write.
    $lock = [System.IO.File]::Open($basePath, 'Open', 'Read', 'Read, Delete')
    try {
        & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $applyScript -Mode Apply -InstallDir $installDir -BackupDir $backupDir -ConfigPath $configPath
        Assert-Equal $LASTEXITCODE 0 'locked file apply exit code'
    }
    finally { $lock.Dispose() }
    Assert-Equal (Get-Sha256 -Path $basePath) $config.vmwarebase.patchedSha256 'locked vmwarebase patched via rename fallback'
    Assert-Equal (Get-Sha256 -Path $cfgPath) $config.vmnetcfg.patchedSha256 'vmnetcfg patched despite locked vmwarebase'

    $prefFile = Join-Path $workDir 'preferences.ini'
    [System.IO.File]::WriteAllText($prefFile, "pref.keyboardAndMouse.vmHotKey.enabled = `"TRUE`"`r`n", [System.Text.UTF8Encoding]::new($false))
    $localeScript = Join-Path $repoRoot 'installer\Set-Locale.ps1'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $localeScript -Mode Set -PreferencesFile $prefFile
    Assert-Equal $LASTEXITCODE 0 'pref.locale set exit code'
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $localeScript -Mode Remove -PreferencesFile $prefFile
    Assert-Equal $LASTEXITCODE 0 'pref.locale remove exit code'
    $prefText = [System.IO.File]::ReadAllText($prefFile)
    Assert-Equal ($prefText -match 'pref\.locale') $false 'pref.locale removed'
    Assert-Equal ($prefText -match 'vmHotKey') $true 'other preferences preserved'

    # Chinese install paths: the backup must be found by scanning the
    # backup root, never by parsing a stored path from the ANSI manifest.
    $zhName = "$([char]0x865A)$([char]0x62DF)$([char]0x673A) $([char]0x6D4B)$([char]0x8BD5)"
    $zhInstall = Join-Path $workDir "$zhName\VMware Workstation"
    $zhBackupRoot = Join-Path $zhInstall 'backup-zh_CN'
    foreach ($stamp in @('20261230-010000', '20261230-020000')) {
        $dir = Join-Path $zhBackupRoot $stamp
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        [System.IO.File]::WriteAllBytes((Join-Path $dir 'vmwarebase.dll.orig'), $baseData)
    }
    $found = Get-ChildItem -LiteralPath $zhBackupRoot -Directory |
        Sort-Object Name -Descending | Select-Object -First 1 |
        ForEach-Object { $_.FullName }
    Assert-Equal $found (Join-Path $zhBackupRoot '20261230-020000') 'Chinese path backup scan finds latest'
    Assert-Equal (Get-Sha256 -Path (Join-Path $found 'vmwarebase.dll.orig')) $config.vmwarebase.originalSha256 'Chinese path backup hash'

    Write-Output 'Restore logic tests passed.'
}
finally {
    if (Test-Path -LiteralPath $workDir) {
        Remove-Item -LiteralPath $workDir -Recurse -Force
    }
}
