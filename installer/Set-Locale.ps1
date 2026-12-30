<#
.SYNOPSIS
    Set or remove pref.locale = "zh_CN" in the current user's VMware preferences.ini.
.DESCRIPTION
    Preserves every other line and the original text encoding as far as possible.
    Creates %APPDATA%\VMware\preferences.ini when it does not exist yet.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Set', 'Remove')]
    [string]$Mode,
    [string]$PreferencesFile
)

$ErrorActionPreference = 'Stop'
$localeLine = 'pref.locale = "zh_CN"'
if ($PreferencesFile) {
    $prefFile = $PreferencesFile
    $prefDir = Split-Path $prefFile -Parent
}
else {
    $prefDir = Join-Path $env:APPDATA 'VMware'
    $prefFile = Join-Path $prefDir 'preferences.ini'
}

function Read-PreferencesFile {
    param([string]$Path)

    $bytes = [System.IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        return @{
            Text     = [System.Text.Encoding]::UTF8.GetString($bytes, 3, $bytes.Length - 3)
            Encoding = [System.Text.UTF8Encoding]::new($true)
        }
    }
    if ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) {
        return @{
            Text     = [System.Text.Encoding]::Unicode.GetString($bytes, 2, $bytes.Length - 2)
            Encoding = [System.Text.Encoding]::Unicode
        }
    }
    try {
        $strictUtf8 = [System.Text.UTF8Encoding]::new($false, $true)
        return @{
            Text     = $strictUtf8.GetString($bytes)
            Encoding = [System.Text.UTF8Encoding]::new($false)
        }
    }
    catch {
        return @{
            Text     = [System.Text.Encoding]::Default.GetString($bytes)
            Encoding = [System.Text.Encoding]::Default
        }
    }
}

if (-not (Test-Path -LiteralPath $prefFile)) {
    if ($Mode -eq 'Remove') {
        exit 0
    }
    New-Item -ItemType Directory -Path $prefDir -Force | Out-Null
    [System.IO.File]::WriteAllText(
        $prefFile,
        $localeLine + "`r`n",
        [System.Text.UTF8Encoding]::new($false))
    exit 0
}

$loaded = Read-PreferencesFile -Path $prefFile
$lines = [System.Collections.Generic.List[string]]::new()
foreach ($line in ($loaded.Text -split "`r`n|`n|`r")) {
    $lines.Add($line)
}
# Drop the empty tail produced by a trailing newline; it is re-added on write.
while ($lines.Count -gt 0 -and $lines[$lines.Count - 1] -eq '') {
    $lines.RemoveAt($lines.Count - 1)
}

$found = $false
for ($i = $lines.Count - 1; $i -ge 0; $i--) {
    if ($lines[$i] -match '^\s*pref\.locale\s*=') {
        if ($Mode -eq 'Set' -and -not $found) {
            $lines[$i] = $localeLine
            $found = $true
        }
        else {
            $lines.RemoveAt($i)
        }
    }
}
if ($Mode -eq 'Set' -and -not $found) {
    $lines.Add($localeLine)
}

$text = ''
if ($lines.Count -gt 0) {
    $text = ($lines -join "`r`n") + "`r`n"
}
[System.IO.File]::WriteAllText($prefFile, $text, $loaded.Encoding)
exit 0
