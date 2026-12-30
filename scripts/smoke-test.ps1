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
    [string]$InstallerPath,
    [string]$InstallDir,
    [string]$CaseName = 'default',
    [ValidateSet('Install', 'OfficialFirst', 'RunningCheck', 'OfficialUninstall')]
    [string]$Mode = 'Install',
    [string]$OfficialInstallerPath,
    [switch]$UninstallAfter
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
$installDir = if ($InstallDir) { $InstallDir.TrimEnd('\') } else { Join-Path $programFiles 'VMware\VMware Workstation' }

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

function Invoke-RawProcess {
    param([string]$FilePath, [string]$Arguments)
    $info = [System.Diagnostics.ProcessStartInfo]::new()
    $info.FileName = $FilePath
    $info.Arguments = $Arguments
    $info.UseShellExecute = $true
    $proc = [System.Diagnostics.Process]::Start($info)
    $proc.WaitForExit()
    return $proc.ExitCode
}

if ($Mode -eq 'RunningCheck') {
    Write-Output "Smoke case: $CaseName (VMware/VM process running must abort)"
    $fakeDir = Join-Path $env:TEMP "vmware-fake-$PID"
    New-Item -ItemType Directory -Path $fakeDir -Force | Out-Null
    # ping.exe is standalone; a copied pwsh.exe cannot start without its
    # assemblies, which silently voided this case before.
    $pingPath = Join-Path $env:SystemRoot 'System32\ping.exe'
    $fakes = @()
    foreach ($name in @('vmware.exe', 'vmware-vmx.exe')) {
        $fake = Join-Path $fakeDir $name
        Copy-Item -LiteralPath $pingPath -Destination $fake -Force
        $fakes += Start-Process -FilePath $fake -ArgumentList '-t', '127.0.0.1' -WindowStyle Hidden -PassThru
    }
    try {
        Start-Sleep -Seconds 2
        foreach ($fakeProc in $fakes) {
            if ($fakeProc.HasExited) { throw "Fake process $($fakeProc.ProcessName) exited before the check; simulation invalid." }
        }
        Write-Output "Fake processes running: $(($fakes | ForEach-Object { $_.ProcessName }) -join ', ')"
        $code = Invoke-RawProcess -FilePath $InstallerPath -Arguments "/S /D=$installDir"
        Write-Output "Installer exit code while VMware running: $code"
        if ($code -eq 0) { throw 'Installer should abort while vmware.exe/vmware-vmx.exe is running.' }
        if (Test-Path -LiteralPath (Join-Path $installDir 'vmware.exe')) {
            throw 'Installer installed despite VMware running.'
        }
        Write-Output 'OK: running VMware/VM process aborts installation'
    }
    finally {
        $fakes | ForEach-Object { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue }
        Remove-Item -LiteralPath $fakeDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    return
}

if ($Mode -eq 'OfficialFirst') {
    if (-not $OfficialInstallerPath -or -not (Test-Path -LiteralPath $OfficialInstallerPath)) {
        throw "OfficialInstallerPath not found: $OfficialInstallerPath"
    }
    Write-Output "Smoke case: $CaseName (official first: $OfficialInstallerPath)"
    $officialArgs = '/s /v"/qn EULAS_AGREED=1 ADDLOCAL=ALL REBOOT=ReallySuppress INSTALLDIR="' + $installDir + '""'
    $officialCode = Invoke-RawProcess -FilePath $OfficialInstallerPath -Arguments $officialArgs
    Write-Output "Official installer exit code: $officialCode"
    if ($officialCode -notin @(0, 3010, 1641)) { throw "Official pre-install failed: $officialCode" }
    if (-not (Test-Path -LiteralPath (Join-Path $installDir 'vmware.exe'))) {
        throw "Official pre-install did not land in $installDir"
    }
    Write-Output 'OK: official pre-install landed in expected dir'
}

Write-Output "Smoke case: $CaseName"
Write-Output "Silent installing: $InstallerPath"
Write-Output "Expected install dir: $installDir"
# NSIS /D must be last and unquoted, so pass the raw argument string.
$arguments = if ($InstallDir) { "/S /D=$InstallDir" } else { '/S' }
$startInfo = [System.Diagnostics.ProcessStartInfo]::new()
$startInfo.FileName = $InstallerPath
$startInfo.Arguments = $arguments
$startInfo.UseShellExecute = $true
$process = [System.Diagnostics.Process]::Start($startInfo)
$process.WaitForExit()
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
    $actual = if (Test-Path -LiteralPath $path) { Get-Sha256 -Path $path } else { 'missing' }
    Write-Output "INFO: $($component.fileName) size $(if (Test-Path -LiteralPath $path) { (Get-Item -LiteralPath $path).Length } else { 0 }) actual $actual expected-patched $($component.patchedSha256) expected-original $($component.originalSha256)"
    Assert-Check ($actual -eq $component.patchedSha256) "$($component.fileName) patched hash"
}

$manifest = Join-Path $installDir 'backup-zh_CN\manifest.ini'
Assert-Check (Test-Path -LiteralPath $manifest) 'backup manifest exists'
if (Test-Path -LiteralPath $manifest) {
    # The manifest is written by NSIS in ANSI, so a Chinese install path
    # stored in it corrupts; locate the backup by scanning instead.
    $backupRoot = Join-Path $installDir 'backup-zh_CN'
    $backupDir = Get-ChildItem -LiteralPath $backupRoot -Directory |
        Sort-Object Name -Descending | Select-Object -First 1 |
        ForEach-Object { $_.FullName }
    Write-Output "INFO: backup dir $backupDir"
    if (Test-Path -LiteralPath $backupDir) {
        Get-ChildItem -LiteralPath $backupDir | ForEach-Object { Write-Output "INFO: backup file $($_.Name) $($_.Length)" }
        $patchLog = Join-Path $backupDir 'patch.log'
        if (Test-Path -LiteralPath $patchLog) { Get-Content -LiteralPath $patchLog | ForEach-Object { Write-Output "PATCHLOG: $_" } }
    }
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
$installLocation = $null
if (Test-Path -LiteralPath $uninstallKey) {
    $installLocation = (Get-ItemProperty -LiteralPath $uninstallKey).InstallLocation
}
Assert-Check ($installLocation -eq $installDir) "uninstall InstallLocation is expected dir ($installLocation)"
$vmwareRegPaths = @(
    'HKLM:\SOFTWARE\VMware, Inc.\VMware Workstation',
    'HKLM:\SOFTWARE\WOW6432Node\VMware, Inc.\VMware Workstation'
)
$registryDir = $null
foreach ($regPath in $vmwareRegPaths) {
    if (Test-Path -LiteralPath $regPath) {
        $props = Get-ItemProperty -LiteralPath $regPath
        if ($props.InstallPath) { $registryDir = $props.InstallPath.TrimEnd('\'); break }
    }
}
Write-Output "INFO: registry InstallPath $registryDir"
Assert-Check ($registryDir -eq $installDir) 'registry InstallPath is expected dir'

if ($failures.Count -gt 0) {
    if (-not (Test-Path -LiteralPath $vmwareExe)) {
        throw 'Smoke test failed: official VMware itself did not install on this runner (likely a driver/service environment limitation), so localization could not be verified.'
    }
    throw "Smoke test failed: $($failures -join '; ')"
}

Write-Output 'Smoke test passed: VMware installed with zh_CN localization and network editor patches.'

if ($Mode -eq 'OfficialUninstall') {
    Write-Output 'Uninstalling via the official entry to check residuals'
    $officialKey = @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall') |
        ForEach-Object { Get-ChildItem $_ -ErrorAction SilentlyContinue } |
        ForEach-Object { Get-ItemProperty $_.PSPath } |
        Where-Object { $_.DisplayName -like 'VMware Workstation*' -and $_.DisplayName -notlike '*简体中文版*' -and ($_.QuietUninstallString -or $_.UninstallString) } |
        Select-Object -First 1
    if (-not $officialKey) { throw 'Official uninstall entry not found.' }
    $quiet = $officialKey.QuietUninstallString
    if (-not $quiet) {
        # Official entries may omit QuietUninstallString; derive a silent
        # command from UninstallString instead of failing the case.
        $uninstallString = $officialKey.UninstallString
        if ($uninstallString -match '\{[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}\}') {
            $quiet = "msiexec.exe /X$($Matches[0]) /qn REBOOT=ReallySuppress"
        }
        elseif ($uninstallString -match '(?i)msiexec') {
            $quiet = ($uninstallString -replace '(?i)/I(?=\{)', '/X') + ' /qn REBOOT=ReallySuppress'
        }
        else {
            $quiet = "$uninstallString /quiet /norestart"
        }
        Write-Output "Official QuietUninstallString missing; derived from UninstallString: $uninstallString"
    }
    Write-Output "Official quiet uninstall: $quiet"
    $code = Invoke-RawProcess -FilePath 'cmd.exe' -Arguments "/c $quiet"
    Write-Output "Official uninstall exit code: $code"
    $deadline = (Get-Date).AddMinutes(5)
    while ((Get-Date) -lt $deadline -and (Test-Path -LiteralPath $vmwareExe)) {
        Start-Sleep -Seconds 5
    }
    if (Test-Path -LiteralPath $vmwareExe) { throw 'Official uninstall did not remove vmware.exe.' }
    $residual = (Test-Path -LiteralPath $manifest) -or (Test-Path -LiteralPath $uninstallKey)
    Write-Output "INFO: zh_CN residual after official uninstall: $residual (documented; manual cleanup required)"
    Remove-Item -LiteralPath $installDir -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $uninstallKey -Recurse -Force -ErrorAction SilentlyContinue
    Write-Output 'OK: official uninstall removes VMware; residual documented and cleaned in CI'
    return
}

if ($UninstallAfter) {
    $uninstaller = Join-Path $installDir 'Uninstall-zh_CN.exe'
    Write-Output "Silent uninstalling for next smoke case: $uninstaller"
    $uninstallInfo = [System.Diagnostics.ProcessStartInfo]::new()
    $uninstallInfo.FileName = $uninstaller
    $uninstallInfo.Arguments = '/S'
    $uninstallInfo.UseShellExecute = $true
    $uninstallProcess = [System.Diagnostics.Process]::Start($uninstallInfo)
    $uninstallProcess.WaitForExit()
    Write-Output "Uninstaller exit code: $($uninstallProcess.ExitCode)"
    # The NSIS uninstaller relaunches from temp, so poll for completion.
    $deadline = (Get-Date).AddMinutes(5)
    while ((Get-Date) -lt $deadline -and
        ((Test-Path -LiteralPath $vmwareExe) -or (Test-Path -LiteralPath $uninstallKey))) {
        Start-Sleep -Seconds 5
    }
    if ((Test-Path -LiteralPath $vmwareExe) -or (Test-Path -LiteralPath $uninstallKey)) {
        Write-Output "INFO: vmware.exe exists: $(Test-Path -LiteralPath $vmwareExe)"
        Write-Output "INFO: zh_CN uninstall key exists: $(Test-Path -LiteralPath $uninstallKey)"
        foreach ($view in @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall', 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall')) {
            Get-ChildItem $view -ErrorAction SilentlyContinue |
                ForEach-Object { Get-ItemProperty $_.PSPath } |
                Where-Object { $_.DisplayName -like 'VMware Workstation*' } |
                ForEach-Object { Write-Output "INFO: uninstall entry [$view] $($_.DisplayName) Quiet=$($_.QuietUninstallString) Uninstall=$($_.UninstallString)" }
        }
        Get-Process msiexec, vmware, vmware-authd, vmware-tray -ErrorAction SilentlyContinue |
            ForEach-Object { Write-Output "INFO: process $($_.ProcessName) pid=$($_.Id)" }
        $uninstallLog = Join-Path $env:TEMP 'vmware-zh-uninstall.log'
        if (Test-Path -LiteralPath $uninstallLog) {
            Get-Content -LiteralPath $uninstallLog | ForEach-Object { Write-Output "UNINSTALLLOG: $_" }
        }
        throw "Uninstall did not complete within 5 minutes for case $CaseName."
    }
    Write-Output "OK: uninstall completed for case $CaseName"
}
