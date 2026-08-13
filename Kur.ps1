#Requires -Version 5.1

[CmdletBinding()]
param(
    [string]$InstallDirectory = (Join-Path $env:LOCALAPPDATA 'AutoHotkeyAISelector'),
    [switch]$StartNow,
    [switch]$SkipAutoHotkeyInstall,
    [switch]$SkipShortcuts,
    [switch]$ForcePortableAutoHotkey
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$applicationName = 'AutoHotkey Yapay Zekâ Seçici'
$scriptName = 'F1-YapayZeka-Secici.ahk'
$sourceDirectory = $PSScriptRoot
$sourceScriptPath = Join-Path $sourceDirectory $scriptName
$installedScriptPath = Join-Path $InstallDirectory $scriptName
$startMenuDirectory = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\AutoHotkey Yapay Zekâ Seçici'
$startMenuShortcutPath = Join-Path $startMenuDirectory ($applicationName + '.lnk')
$startupShortcutPath = Join-Path $env:APPDATA ('Microsoft\Windows\Start Menu\Programs\Startup\' + $applicationName + '.lnk')
$autoHotkeyVersion = '2.0.26'
$autoHotkeyArchiveUrl = 'https://github.com/AutoHotkey/AutoHotkey/releases/download/v2.0.26/AutoHotkey_2.0.26.zip'
$autoHotkeyArchiveHash = '43522AA3122A57784AC5DB30ABF85C2244475C36ACD7796E2C993355F9E926AE'
$portableDirectory = Join-Path $InstallDirectory 'AutoHotkey-v2'
$autoHotkeyExecutableName = if ([Environment]::Is64BitOperatingSystem) { 'AutoHotkey64.exe' } else { 'AutoHotkey32.exe' }
$portableExecutablePath = Join-Path $portableDirectory $autoHotkeyExecutableName

function Find-AutoHotkeyExecutable {
    if ($ForcePortableAutoHotkey) {
        if (Test-Path -LiteralPath $portableExecutablePath -PathType Leaf) {
            return (Resolve-Path -LiteralPath $portableExecutablePath).Path
        }
        return $null
    }

    $candidatePaths = @()
    if (-not [string]::IsNullOrWhiteSpace($env:ProgramFiles)) {
        $candidatePaths += Join-Path $env:ProgramFiles ('AutoHotkey\v2\' + $autoHotkeyExecutableName)
    }
    if (-not [string]::IsNullOrWhiteSpace(${env:ProgramFiles(x86)})) {
        $candidatePaths += Join-Path ${env:ProgramFiles(x86)} ('AutoHotkey\v2\' + $autoHotkeyExecutableName)
    }
    $candidatePaths += $portableExecutablePath

    foreach ($candidatePath in $candidatePaths) {
        if (Test-Path -LiteralPath $candidatePath -PathType Leaf) {
            return (Resolve-Path -LiteralPath $candidatePath).Path
        }
    }

    return $null
}

function Install-PortableAutoHotkey {
    $temporaryArchivePath = Join-Path ([IO.Path]::GetTempPath()) ('AutoHotkey_' + [Guid]::NewGuid().ToString('N') + '.zip')
    try {
        Invoke-WebRequest -Uri $autoHotkeyArchiveUrl -OutFile $temporaryArchivePath -UseBasicParsing
        $downloadHash = (Get-FileHash -LiteralPath $temporaryArchivePath -Algorithm SHA256).Hash
        if ($downloadHash -ne $autoHotkeyArchiveHash) {
            throw 'AutoHotkey paketinin SHA-256 doğrulaması başarısız oldu.'
        }
        New-Item -ItemType Directory -Path $portableDirectory -Force | Out-Null
        Expand-Archive -LiteralPath $temporaryArchivePath -DestinationPath $portableDirectory -Force
    } finally {
        if (Test-Path -LiteralPath $temporaryArchivePath) {
            Remove-Item -LiteralPath $temporaryArchivePath -Force
        }
    }

    if (-not (Test-Path -LiteralPath $portableExecutablePath -PathType Leaf)) {
        throw 'Portable AutoHotkey çalıştırılabilir dosyası kurulamadı.'
    }

    return $portableExecutablePath
}

function New-ApplicationShortcut {
    param(
        [Parameter(Mandatory = $true)][string]$ShortcutPath,
        [Parameter(Mandatory = $true)][string]$TargetPath,
        [Parameter(Mandatory = $true)][string]$Arguments,
        [Parameter(Mandatory = $true)][string]$WorkingDirectory
    )

    $shortcutDirectory = Split-Path -Parent $ShortcutPath
    New-Item -ItemType Directory -Path $shortcutDirectory -Force | Out-Null
    $shell = New-Object -ComObject WScript.Shell
    try {
        $shortcut = $shell.CreateShortcut($ShortcutPath)
        $shortcut.TargetPath = $TargetPath
        $shortcut.Arguments = $Arguments
        $shortcut.WorkingDirectory = $WorkingDirectory
        $shortcut.Description = $applicationName
        $shortcut.IconLocation = $TargetPath + ',0'
        $shortcut.Save()
    } finally {
        if ($null -ne $shell) {
            [Runtime.InteropServices.Marshal]::FinalReleaseComObject($shell) | Out-Null
        }
    }
}

if (-not (Test-Path -LiteralPath $sourceScriptPath -PathType Leaf)) {
    throw "$scriptName kurucu ile aynı klasörde bulunamadı."
}

New-Item -ItemType Directory -Path $InstallDirectory -Force | Out-Null
Copy-Item -LiteralPath $sourceScriptPath -Destination $installedScriptPath -Force

$autoHotkeyExecutablePath = Find-AutoHotkeyExecutable
if ([string]::IsNullOrWhiteSpace($autoHotkeyExecutablePath)) {
    if ($SkipAutoHotkeyInstall) {
        throw 'AutoHotkey v2 bulunamadı ve otomatik kurulum atlandı.'
    }
    $autoHotkeyExecutablePath = Install-PortableAutoHotkey
}

$validationProcess = Start-Process -FilePath $autoHotkeyExecutablePath -ArgumentList @('/ErrorStdOut', '/Validate', ('"' + $installedScriptPath + '"')) -Wait -PassThru -WindowStyle Hidden
if ($validationProcess.ExitCode -ne 0) {
    throw 'Kurulan AutoHotkey script doğrulaması başarısız oldu.'
}

$quotedScriptPath = '"' + $installedScriptPath + '"'
if (-not $SkipShortcuts) {
    New-ApplicationShortcut -ShortcutPath $startMenuShortcutPath -TargetPath $autoHotkeyExecutablePath -Arguments $quotedScriptPath -WorkingDirectory $InstallDirectory
    New-ApplicationShortcut -ShortcutPath $startupShortcutPath -TargetPath $autoHotkeyExecutablePath -Arguments $quotedScriptPath -WorkingDirectory $InstallDirectory
}

if ($StartNow) {
    Start-Process -FilePath $autoHotkeyExecutablePath -ArgumentList @($quotedScriptPath) -WorkingDirectory $InstallDirectory | Out-Null
}

[pscustomobject]@{
    Basarili = $true
    Uygulama = $applicationName
    Surum = '1.0.0'
    AutoHotkeySurumu = $autoHotkeyVersion
    KurulumDizini = $InstallDirectory
    Script = $installedScriptPath
    Calistirici = $autoHotkeyExecutablePath
    BaslangicKisayolu = if ($SkipShortcuts) { $null } else { $startupShortcutPath }
    Baslatildi = [bool]$StartNow
}
