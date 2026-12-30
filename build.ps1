<#
.SYNOPSIS
    Build the VMware Workstation Simplified Chinese installer for one version.
.DESCRIPTION
    Version data lives in versions.json. Inputs are downloaded and verified
    against the pinned size and SHA256 for that exact build, so localization
    resources from another version can never be packaged silently.
    Neither the official installer nor the language DLLs are kept in git.
.EXAMPLE
    ./build.ps1 -Version 26H2
#>
[CmdletBinding()]
param(
    [string]$Version,
    [string]$PayloadDir,
    [string]$OutputDir
)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$repoRoot = $PSScriptRoot

$config = Get-Content -LiteralPath (Join-Path $repoRoot 'versions.json') -Raw |
    ConvertFrom-Json
if (-not $Version) { $Version = $config.defaultVersion }
$entry = $config.versions.$Version
if (-not $entry) {
    $known = ($config.versions.PSObject.Properties.Name) -join ', '
    throw "Version '$Version' is not in versions.json (known: $known). Add its entry first; refusing to reuse another version's resources."
}

$missing = @()
function Assert-ConfigValue {
    param([string]$Name, $Value)
    if ($null -eq $Value -or "$Value" -eq '' -or "$Value" -eq '0') {
        $script:missing += $Name
    }
}

Assert-ConfigValue 'label' $entry.label
Assert-ConfigValue 'productVersion' $entry.productVersion
Assert-ConfigValue 'build' $entry.build
Assert-ConfigValue 'official.fileName' $entry.official.fileName
Assert-ConfigValue 'official.url' $entry.official.url
Assert-ConfigValue 'official.size' $entry.official.size
Assert-ConfigValue 'official.sha256' $entry.official.sha256
Assert-ConfigValue 'architecture' $entry.architecture
Assert-ConfigValue 'defaultInstallDir' $entry.defaultInstallDir
Assert-ConfigValue 'localization.repository' $entry.localization.repository
Assert-ConfigValue 'localization.commit' $entry.localization.commit
Assert-ConfigValue 'localization.directory' $entry.localization.directory
Assert-ConfigValue 'localization.vmsg.generated.sha256' $entry.localization.vmsg.generated.sha256
Assert-ConfigValue 'patches.vmwarebase.originalSha256' $entry.patches.vmwarebase.originalSha256
Assert-ConfigValue 'patches.vmwarebase.patchedSha256' $entry.patches.vmwarebase.patchedSha256
Assert-ConfigValue 'patches.vmnetcfg.originalSha256' $entry.patches.vmnetcfg.originalSha256
Assert-ConfigValue 'patches.vmnetcfg.patchedSha256' $entry.patches.vmnetcfg.patchedSha256
$requiredFiles = @('vmui-zh_CN.dll', 'vmappsdk-zh_CN.dll', 'vmware.vmsg')
if ($entry.localization.replaceTray) { $requiredFiles += 'vmware-tray.exe' }
foreach ($required in $requiredFiles) {
    if ($required -notin @($entry.localization.files | ForEach-Object { $_.name })) {
        $missing += "localization.files[$required]"
    }
}
if (-not $entry.ready -or $missing.Count -gt 0) {
    throw "Version '$Version' is not ready to build. Missing in versions.json: $($missing -join ', '). Provide the official $Version installer and its matching zh_CN resources first; refusing to substitute another version's package or resources."
}
if ($entry.label -ne $Version) {
    throw "versions.json key '$Version' does not match label '$($entry.label)'. Build aborted."
}
# Cross-checks keep one version's resources from being packaged for another.
if ($entry.official.fileName -notlike "*$($entry.label)*" -or
    $entry.official.fileName -notlike "*$($entry.build)*") {
    throw "Official file name '$($entry.official.fileName)' does not contain label '$($entry.label)' and build '$($entry.build)'. Build aborted."
}
if ($entry.official.url -notlike "*/releases/download/official/$($entry.official.fileName)") {
    throw "Official URL must follow the fixed pattern .../releases/download/official/<official file name>. Build aborted."
}
# Approved resource reuse is pinned per version, so the directory name is not the gate.
if ($entry.architecture -notin @('x86', 'x64')) {
    throw "Architecture '$($entry.architecture)' is not x86 or x64. Build aborted."
}
$expectedInstallDir = if ($entry.architecture -eq 'x86') { 'ProgramFilesX86' } else { 'ProgramFiles64' }
if ($entry.defaultInstallDir -ne $expectedInstallDir) {
    throw "defaultInstallDir '$($entry.defaultInstallDir)' does not match architecture '$($entry.architecture)'. Build aborted."
}
foreach ($file in @($entry.official) + @($entry.localization.files)) {
    if ($file.sha256 -notmatch '^[0-9a-f]{64}$' -or $file.size -le 0) {
        throw "versions.json entry '$Version' has an invalid size or SHA256. Build aborted."
    }
}

if (-not $PayloadDir) { $PayloadDir = Join-Path $repoRoot "build\payload\$Version" }
if (-not $OutputDir) { $OutputDir = Join-Path $repoRoot 'dist' }
$zhDir = Join-Path $PayloadDir 'zh_CN'
New-Item -ItemType Directory -Path $zhDir -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $PayloadDir 'vmsg') -Force | Out-Null
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null

$inputs = @(
    @{
        Name   = $entry.official.fileName
        Url    = $entry.official.url
        Path   = Join-Path $PayloadDir $entry.official.fileName
        Size   = [long]$entry.official.size
        Sha256 = $entry.official.sha256
    }
)
foreach ($file in $entry.localization.files) {
    $targetDir = switch ($file.target) {
        'zh_CN' { $zhDir }
        'vmsg-base' { Join-Path $PayloadDir 'vmsg' }
        default { $PayloadDir }
    }
    $inputs += @{
        Name   = $file.name
        Url    = "https://raw.githubusercontent.com/$($entry.localization.repository)/$($entry.localization.commit)/$($entry.localization.directory)/$($file.name)"
        Path   = Join-Path $targetDir $file.name
        Size   = [long]$file.size
        Sha256 = $file.sha256
    }
}

if ($entry.localization.vmsg.supplement) {
    $supplement = $entry.localization.vmsg.supplement
    $inputs += @{
        Name   = 'vmware.vmsg (supplement)'
        Url    = "https://raw.githubusercontent.com/$($supplement.repository)/$($supplement.commit)/$($supplement.directory)/$($supplement.name)"
        Path   = Join-Path $PayloadDir 'vmsg\vmware-supplement.vmsg'
        Size   = [long]$supplement.size
        Sha256 = $supplement.sha256
    }
}

function Test-InputFile {
    param([hashtable]$InputFile)
    if (-not (Test-Path -LiteralPath $InputFile.Path)) { return $false }
    if ((Get-Item -LiteralPath $InputFile.Path).Length -ne $InputFile.Size) { return $false }
    $hash = (Get-FileHash -LiteralPath $InputFile.Path -Algorithm SHA256).Hash.ToLowerInvariant()
    return $hash -eq $InputFile.Sha256
}

foreach ($inputFile in $inputs) {
    if (Test-InputFile -InputFile $inputFile) {
        Write-Output "OK (cached): $($inputFile.Name)"
        continue
    }
    Write-Output "Downloading: $($inputFile.Name)"
    $tmpPath = "$($inputFile.Path).download"
    if (Test-Path -LiteralPath $tmpPath) { Remove-Item -LiteralPath $tmpPath -Force }
    & curl.exe -L --fail --retry 3 --output $tmpPath $inputFile.Url
    if ($LASTEXITCODE -ne 0) { throw "Download failed: $($inputFile.Url)" }
    Move-Item -LiteralPath $tmpPath -Destination $inputFile.Path -Force
    if (-not (Test-InputFile -InputFile $inputFile)) {
        $actualSize = (Get-Item -LiteralPath $inputFile.Path).Length
        $actualHash = (Get-FileHash -LiteralPath $inputFile.Path -Algorithm SHA256).Hash.ToLowerInvariant()
        throw "Verification failed for $($inputFile.Name): size $actualSize (expected $($inputFile.Size)), SHA256 $actualHash (expected $($inputFile.Sha256)). Build aborted."
    }
    Write-Output "OK: $($inputFile.Name) SHA256 $($inputFile.Sha256)"
}

# Generating vmsg from the official package keeps key coverage from drifting silently.
$sevenZip = $null
$command = Get-Command 7z.exe -ErrorAction SilentlyContinue
if ($command) { $sevenZip = $command.Source }
if (-not $sevenZip) {
    foreach ($candidate in @(
        "$env:ProgramFiles\7-Zip\7z.exe",
        "${env:ProgramFiles(x86)}\7-Zip\7z.exe"
    )) {
        if (Test-Path -LiteralPath $candidate) { $sevenZip = $candidate; break }
    }
}
if (-not $sevenZip) {
    throw '7z.exe not found. Install 7-Zip first (for example: choco install 7zip -y); it extracts the target vmsg key set from the official installer.'
}
$extractDir = Join-Path $PayloadDir 'extract'
New-Item -ItemType Directory -Path $extractDir -Force | Out-Null
$officialPath = Join-Path $PayloadDir $entry.official.fileName
# 7-Zip warns on the bootstrapper overlay; size and hash below are the actual gate.
& $sevenZip e -y "-o$extractDir" $officialPath 'Workstation.cab' | Out-Null
$cabPath = Join-Path $extractDir 'Workstation.cab'
if (-not (Test-Path -LiteralPath $cabPath)) {
    throw "Workstation.cab could not be extracted from $($entry.official.fileName)."
}
& $sevenZip e -y "-o$extractDir" $cabPath '_vmware.vmsg_ja' '_vmware.vmsg_es' | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Extracting target vmsg files failed: $LASTEXITCODE" }
foreach ($target in @(
    @{ Name = '_vmware.vmsg_ja'; Size = [long]$entry.localization.vmsg.targetJa.size; Sha256 = $entry.localization.vmsg.targetJa.sha256 },
    @{ Name = '_vmware.vmsg_es'; Size = [long]$entry.localization.vmsg.targetEs.size; Sha256 = $entry.localization.vmsg.targetEs.sha256 }
)) {
    $targetPath = Join-Path $extractDir $target.Name
    if (-not (Test-Path -LiteralPath $targetPath) -or
        (Get-Item -LiteralPath $targetPath).Length -ne $target.Size -or
        (Get-FileHash -LiteralPath $targetPath -Algorithm SHA256).Hash.ToLowerInvariant() -ne $target.Sha256) {
        throw "Target vmsg $($target.Name) does not match versions.json for $Version. Build aborted."
    }
}
$python = Get-Command python.exe -ErrorAction SilentlyContinue
if (-not $python) { $python = Get-Command python3.exe -ErrorAction SilentlyContinue }
if (-not $python) { throw 'python.exe not found; it runs scripts/merge-vmsg.py.' }
$mergeArgs = @(
    (Join-Path $repoRoot 'scripts\merge-vmsg.py'),
    '--target-ja', (Join-Path $extractDir '_vmware.vmsg_ja'),
    '--target-es', (Join-Path $extractDir '_vmware.vmsg_es'),
    '--base', (Join-Path $PayloadDir 'vmsg\vmware.vmsg'),
    '--manual', (Join-Path $repoRoot 'localization\vmsg-manual.json'),
    '--output', (Join-Path $zhDir 'vmware.vmsg'),
    '--report', (Join-Path $PayloadDir 'vmsg-report.json')
)
if ($entry.localization.vmsg.supplement) {
    $mergeArgs += @('--supplement', (Join-Path $PayloadDir 'vmsg\vmware-supplement.vmsg'))
}
& $python.Source @mergeArgs
if ($LASTEXITCODE -ne 0) { throw "merge-vmsg.py failed with exit code $LASTEXITCODE." }
$generatedPath = Join-Path $zhDir 'vmware.vmsg'
$generatedSize = (Get-Item -LiteralPath $generatedPath).Length
$generatedHash = (Get-FileHash -LiteralPath $generatedPath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($generatedSize -ne [long]$entry.localization.vmsg.generated.size -or
    $generatedHash -ne $entry.localization.vmsg.generated.sha256) {
    throw "Generated vmware.vmsg mismatch: size $generatedSize, SHA256 $generatedHash (expected $($entry.localization.vmsg.generated.size), $($entry.localization.vmsg.generated.sha256)). Build aborted."
}
Write-Output "OK: generated vmware.vmsg SHA256 $generatedHash"

# Patch offsets stay only in versions.json, passed to NSIS via this generated file.
$entry.patches | ConvertTo-Json -Depth 5 |
    Set-Content -LiteralPath (Join-Path $PayloadDir 'patch-config.json') -Encoding UTF8

$makensis = $null
$command = Get-Command makensis.exe -ErrorAction SilentlyContinue
if ($command) { $makensis = $command.Source }
if (-not $makensis) {
    foreach ($candidate in @(
        "${env:ProgramFiles(x86)}\NSIS\makensis.exe",
        "$env:ProgramFiles\NSIS\makensis.exe"
    )) {
        if (Test-Path -LiteralPath $candidate) {
            $makensis = $candidate
            break
        }
    }
}
if (-not $makensis) {
    throw 'makensis.exe not found. Install NSIS 3 first (for example: choco install nsis -y).'
}

# Keeping the official file name keeps the download URL unchanged.
$outputName = $entry.official.fileName
$outputPath = Join-Path $OutputDir $outputName
$scriptPath = Join-Path $repoRoot 'installer\VMwareWorkstation-zh_CN.nsi'
$replaceTray = if ($entry.localization.replaceTray) { '1' } else { '0' }
Write-Output "Compiling $outputName with $makensis ..."
$makensisOutput = & $makensis /V3 `
    "/DPAYLOAD_DIR=$PayloadDir" `
    "/DOUTPUT_FILE=$outputPath" `
    "/DVERSION_LABEL=$($entry.label)" `
    "/DPRODUCT_VERSION=$($entry.productVersion)" `
    "/DBUILD_NUMBER=$($entry.build)" `
    "/DOFFICIAL_EXE=$($entry.official.fileName)" `
    "/DREPLACE_TRAY=$replaceTray" `
    "/DDEFAULT_INSTALL_DIR=$($entry.defaultInstallDir)" `
    $scriptPath 2>&1
$makensisExit = $LASTEXITCODE
$makensisOutput | ForEach-Object { Write-Output $_ }
if ($makensisExit -ne 0) { throw "makensis failed with exit code $makensisExit." }
if ($makensisOutput -match 'warning') {
    throw 'makensis produced warnings; the build gate requires zero warnings.'
}
if (-not (Test-Path -LiteralPath $outputPath)) {
    throw "Installer was not produced: $outputPath"
}

$outputItem = Get-Item -LiteralPath $outputPath
$outputHash = (Get-FileHash -LiteralPath $outputPath -Algorithm SHA256).Hash.ToLowerInvariant()
"$outputHash  $outputName" |
    Set-Content -LiteralPath (Join-Path $OutputDir 'SHA256SUMS.txt') -Encoding ascii
Write-Output "Built: $outputPath"
Write-Output "Size: $($outputItem.Length) bytes"
Write-Output "SHA256: $outputHash"
