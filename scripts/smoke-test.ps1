<#
.SYNOPSIS
    Silent-install smoke test for the built zh_CN installer (CI runner).
.DESCRIPTION
    Failure is classified as packaging (VMware installed, localization
    missing) or environment (official VMware itself did not install, which
    can happen on CI runners without driver/service support).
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
    $installerName = "VMware-Workstation-Full-$($entry.label)-$($entry.build)-zh_CN.exe"
    $InstallerPath = Join-Path $repoRoot "dist\$installerName"
}
$installDir = Join-Path $env:ProgramFiles 'VMware\VMware Workstation'

if (-not (Test-Path -LiteralPath $InstallerPath)) {
    throw "Installer not found: $InstallerPath"
}

Write-Output "Silent installing: $InstallerPath"
$process = Start-Process -FilePath $InstallerPath -ArgumentList '/S' -Wait -PassThru
Write-Output "Installer exit code: $($process.ExitCode)"
if ($process.ExitCode -notin @(0, 3010, 1641)) {
    throw "Installer failed with exit code $($process.ExitCode)."
}

$checks = [ordered]@{
    'vmware.exe'                        = Join-Path $installDir 'vmware.exe'
    'messages\zh_CN\vmui-zh_CN.dll'     = Join-Path $installDir 'messages\zh_CN\vmui-zh_CN.dll'
    'messages\zh_CN\vmappsdk-zh_CN.dll' = Join-Path $installDir 'messages\zh_CN\vmappsdk-zh_CN.dll'
    'messages\zh_CN\vmware.vmsg'        = Join-Path $installDir 'messages\zh_CN\vmware.vmsg'
    'Uninstall-zh_CN.exe'               = Join-Path $installDir 'Uninstall-zh_CN.exe'
}
if ($entry.localization.replaceTray) {
    $checks['vmware-tray.exe'] = Join-Path $installDir 'vmware-tray.exe'
}
$missing = @()
foreach ($check in $checks.GetEnumerator()) {
    if (Test-Path -LiteralPath $check.Value) {
        Write-Output "OK: $($check.Key)"
    }
    else {
        Write-Output "MISSING: $($check.Key) ($($check.Value))"
        $missing += $check.Key
    }
}

$prefFile = Join-Path $env:APPDATA 'VMware\preferences.ini'
$localeOk = $false
if (Test-Path -LiteralPath $prefFile) {
    $localeOk = [bool](Select-String -LiteralPath $prefFile -Pattern '^\s*pref\.locale\s*=\s*"zh_CN"' -Quiet)
}
Write-Output "pref.locale zh_CN: $localeOk ($prefFile)"

$uninstallKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\VMwareWorkstation-zh_CN'
$registryOk = Test-Path -LiteralPath $uninstallKey
Write-Output "Chinese uninstall entry: $registryOk"

if ($missing.Count -gt 0 -or -not $localeOk -or -not $registryOk) {
    if (-not (Test-Path -LiteralPath (Join-Path $installDir 'vmware.exe'))) {
        throw 'Smoke test failed: official VMware itself did not install on this runner (likely a driver/service environment limitation), so localization could not be verified.'
    }
    throw "Smoke test failed: VMware installed but localization is incomplete. Missing: $($missing -join ', '); pref.locale ok: $localeOk; registry ok: $registryOk."
}

Write-Output 'Smoke test passed: VMware installed with zh_CN localization.'
