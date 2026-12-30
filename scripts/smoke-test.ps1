<#
.SYNOPSIS
    Silent-install smoke test for the built zh_CN installer (CI runner).
.DESCRIPTION
    Verifies the installed tree against versions.json: zh_CN files and
    generated vmsg hashes, tray strategy, patched vmwarebase/vmnetcfg
    hashes, original backups, pref.locale and the Chinese uninstall
    entry. GUI language itself can only be confirmed on a real machine.
#>
[CmdletBinding()]
param(
    [string]$Version,
    [string]$InstallerPath
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
$config = Get-Content -LiteralPath (Join-Path $repoRoot 'versions.json') -Raw |
    ConvertFrom-Json
if (-not $Version) { $Version = $config.defaultVersion }
$entry = $config.versions.$Version
if (-not $entry) { throw "Version '$Version' is not in versions.json." }
if (-not $InstallerPath) {
    $InstallerPath = Join-Path $repoRoot "dist\$($entry.official.fileName)"
}
$programFiles = if ($entry.defaultInstallDir -eq 'ProgramFilesX86') {
    ${env:ProgramFiles(x86)}
}
else {
    $env:ProgramFiles
}
$installDir = Join-Path $programFiles 'VMware\VMware Workstation'

if (-not (Test-Path -LiteralPath $InstallerPath)) {
    throw "Installer not found: $InstallerPath"
}

function Get-Sha256 {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Get-PeMachine {
    param([string]$Path)
    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $peOffset = [BitConverter]::ToInt32($bytes, 0x3C)
    return [BitConverter]::ToUInt16($bytes, $peOffset + 4)
}

Write-Output "Silent installing: $InstallerPath"
$process = Start-Process -FilePath $InstallerPath -ArgumentList '/S' -Wait -PassThru
Write-Output "Installer exit code: $($process.ExitCode)"
if ($process.ExitCode -notin @(0, 3010, 1641)) {
    throw "Installer failed with exit code $($process.ExitCode)."
}

$failures = [System.Collections.Generic.List[string]]::new()
function Assert-Check {
    param([bool]$Condition, [string]$Name)
    if ($Condition) {
        Write-Output "OK: $Name"
    }
    else {
        Write-Output "FAIL: $Name"
        $script:failures.Add($Name)
    }
}

$expectedMachine = if ($entry.architecture -eq 'x86') { 0x014C } else { 0x8664 }
$vmwareExe = Join-Path $installDir 'vmware.exe'
Assert-Check (Test-Path -LiteralPath $vmwareExe) 'vmware.exe exists'
if (Test-Path -LiteralPath $vmwareExe) {
    Assert-Check ((Get-PeMachine -Path $vmwareExe) -eq $expectedMachine) "vmware.exe architecture $($entry.architecture)"
}

foreach ($file in $entry.localization.files) {
    if ($file.target -eq 'zh_CN') {
        $path = Join-Path $installDir "messages\zh_CN\$($file.name)"
        Assert-Check ((Test-Path -LiteralPath $path) -and (Get-Sha256 -Path $path) -eq $file.sha256) "messages\zh_CN\$($file.name) hash"
    }
}
$vmsgPath = Join-Path $installDir 'messages\zh_CN\vmware.vmsg'
Assert-Check ((Test-Path -LiteralPath $vmsgPath) -and (Get-Sha256 -Path $vmsgPath) -eq $entry.localization.vmsg.generated.sha256) 'generated vmware.vmsg hash'

$trayPath = Join-Path $installDir 'vmware-tray.exe'
Assert-Check (Test-Path -LiteralPath $trayPath) 'vmware-tray.exe exists'
if (Test-Path -LiteralPath $trayPath) {
    Assert-Check ((Get-PeMachine -Path $trayPath) -eq $expectedMachine) "vmware-tray.exe architecture $($entry.architecture)"
    $expectedTrayHash = if ($entry.localization.replaceTray) {
        ($entry.localization.files | Where-Object { $_.name -eq 'vmware-tray.exe' }).sha256
    }
    else {
        $entry.localization.officialTray.sha256
    }
    Assert-Check ((Get-Sha256 -Path $trayPath) -eq $expectedTrayHash) "vmware-tray.exe hash ($($entry.localization.trayStrategy))"
}

foreach ($component in @($entry.patches.vmwarebase, $entry.patches.vmnetcfg)) {
    $path = Join-Path $installDir $component.fileName
    Assert-Check ((Test-Path -LiteralPath $path) -and (Get-Sha256 -Path $path) -eq $component.patchedSha256) "$($component.fileName) patched hash"
}

$manifest = Join-Path $installDir 'backup-zh_CN\manifest.ini'
Assert-Check (Test-Path -LiteralPath $manifest) 'backup manifest exists'
if (Test-Path -LiteralPath $manifest) {
    $backupLine = Select-String -LiteralPath $manifest -Pattern '^BackupDir=(.+)$' |
        Select-Object -First 1
    $backupDir = $backupLine.Matches[0].Groups[1].Value.Trim()
    foreach ($component in @($entry.patches.vmwarebase, $entry.patches.vmnetcfg)) {
        $backup = Join-Path $backupDir "$($component.fileName).orig"
        Assert-Check ((Test-Path -LiteralPath $backup) -and (Get-Sha256 -Path $backup) -eq $component.originalSha256) "$($component.fileName) backup is pinned original"
    }
}

$prefFile = Join-Path $env:APPDATA 'VMware\preferences.ini'
$localeOk = (Test-Path -LiteralPath $prefFile) -and
    [bool](Select-String -LiteralPath $prefFile -Pattern '^\s*pref\.locale\s*=\s*"zh_CN"' -Quiet)
Assert-Check $localeOk 'pref.locale zh_CN'

$uninstallKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\VMwareWorkstation-zh_CN'
$displayName = $null
if (Test-Path -LiteralPath $uninstallKey) {
    $displayName = (Get-ItemProperty -LiteralPath $uninstallKey).DisplayName
}
Assert-Check ($displayName -eq "VMware Workstation Pro $Version 简体中文版") "Chinese uninstall entry ($displayName)"
Assert-Check (Test-Path -LiteralPath (Join-Path $installDir 'Uninstall-zh_CN.exe')) 'Uninstall-zh_CN.exe exists'

if ($failures.Count -gt 0) {
    if (-not (Test-Path -LiteralPath $vmwareExe)) {
        throw 'Smoke test failed: official VMware itself did not install on this runner (likely a driver/service environment limitation), so localization could not be verified.'
    }
    throw "Smoke test failed: $($failures -join '; ')"
}

Write-Output 'Smoke test passed: VMware installed with zh_CN localization and network editor patches.'
