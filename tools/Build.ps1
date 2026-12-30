# SPDX-License-Identifier: GPL-3.0-or-later
# ScreenSaverPack - Copyright (c) 2026 Markus Debus
# https://github.com/fixsomebits/ScreenSaverPack

<#
.SYNOPSIS
    Builds the ScreenSaverPack setup (dist\ScreenSaverPack-<version>-Setup.exe).

.DESCRIPTION
    1. Runs tools\Fetch-Payload.ps1: downloads the screen saver releases listed
       in packages.json, checks SHA-256 and signatures, fills payload\.
    2. Compiles installer\ScreenSaverPack.iss with the Inno Setup compiler
       (ISCC.exe, Inno Setup 6.5 or later). With -Sign, Inno Setup signs the
       setup and the uninstaller during compilation.
    3. Prints the SHA-256 of the setup and writes release notes for GitHub
       (dist\ScreenSaverPack-<version>-release-notes.md) from
       docs\release-notes-template.md.

.PARAMETER Sign
    Sign setup and uninstaller. Without -SignCommand, signtool.exe from the
    Windows SDK is used with the certificate chosen by -CertThumbprint (or,
    without it, the best certificate found automatically, signtool /a).

.PARAMETER SignCommand
    Own signing command for Inno Setup. $f is replaced by the quoted file
    name, $q by a double quote. Example:
      -SignCommand '$qC:\Tools\SignFile.exe$q $f'

.PARAMETER PresignedUninstaller
    Sign the uninstaller separately instead of with -Sign: the first run stops
    and leaves signed-uninstaller\uninst-<inno version>-<hash>.exe. Sign this
    file with any tool and run the build again with -PresignedUninstaller;
    the signed uninstaller is then embedded. Sign the setup afterwards.
    The uninstaller changes with every version of the pack.

.PARAMETER CertThumbprint
    SHA-1 thumbprint of the code signing certificate (signtool /sha1).

.PARAMETER TimestampUrl
    RFC 3161 time stamp server for signtool (default: Certum).

.PARAMETER ISCC
    Path to ISCC.exe if it is not found automatically.

.PARAMETER SkipFetch
    Use the existing payload\ folder instead of running Fetch-Payload.ps1.

.PARAMETER SkipSignatureCheck
    Passed to Fetch-Payload.ps1: do not check the signatures of the .scr files.

.EXAMPLE
    build.cmd
    Unsigned test build.
.EXAMPLE
    build.cmd -Sign -CertThumbprint 0123456789ABCDEF0123456789ABCDEF01234567
    Signed release build.
#>
[CmdletBinding()]
param(
    [switch]$Sign,
    [switch]$PresignedUninstaller,
    [string]$SignCommand,
    [string]$CertThumbprint,
    [string]$TimestampUrl = 'http://time.certum.pl',
    [string]$ISCC,
    [switch]$SkipFetch,
    [switch]$SkipSignatureCheck
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$Root      = Split-Path -Parent $PSScriptRoot
$OnWindows = ($PSVersionTable.PSEdition -eq 'Desktop') -or ((Get-Variable -Name IsWindows -ErrorAction SilentlyContinue) -and $IsWindows)
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Find-ISCC {
    if ($ISCC) {
        if (-not (Test-Path -LiteralPath $ISCC)) { throw "ISCC not found: $ISCC" }
        return $ISCC
    }
    if ($env:ISCC -and (Test-Path -LiteralPath $env:ISCC)) { return $env:ISCC }
    $cmd = Get-Command ISCC.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $candidates = @()
    foreach ($base in @(${env:ProgramFiles(x86)}, $env:ProgramFiles, (Join-Path ([string]$env:LOCALAPPDATA) 'Programs'))) {
        if ($base) { $candidates += Join-Path $base 'Inno Setup 6\ISCC.exe' }
    }
    foreach ($c in $candidates) { if (Test-Path -LiteralPath $c) { return $c } }
    throw "Inno Setup 6 (ISCC.exe) was not found. Install it (https://jrsoftware.org/isdl.php, e.g. 'winget install JRSoftware.InnoSetup') or pass -ISCC <path>."
}

function Find-SignTool {
    $cmd = Get-Command signtool.exe -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    $kits = Join-Path ([string]${env:ProgramFiles(x86)}) 'Windows Kits\10\bin'
    if (Test-Path -LiteralPath $kits) {
        $tool = Get-ChildItem -LiteralPath $kits -Recurse -Filter signtool.exe -ErrorAction SilentlyContinue |
            Where-Object { $_.Directory.Name -eq 'x64' } | Sort-Object FullName -Descending | Select-Object -First 1
        if ($tool) { return $tool.FullName }
    }
    throw 'signtool.exe was not found (Windows SDK). Install the SDK or pass -SignCommand.'
}

# --- 1. Payload --------------------------------------------------------------
if (-not $SkipFetch) {
    & (Join-Path $PSScriptRoot 'Fetch-Payload.ps1') -SkipSignatureCheck:$SkipSignatureCheck
}
$payloadJson = Join-Path $Root 'payload\payload.json'
if (-not (Test-Path -LiteralPath $payloadJson)) { throw 'payload\ is missing - run without -SkipFetch.' }
$payload = [IO.File]::ReadAllText($payloadJson) | ConvertFrom-Json
$version = [string]$payload.packVersion
$manifestVersion = [string]([IO.File]::ReadAllText((Join-Path $Root 'packages.json')) | ConvertFrom-Json).packVersion
if ($version -ne $manifestVersion) { throw "payload\ is for version $version, packages.json says $manifestVersion - run without -SkipFetch." }

# --- 2. Compile ----------------------------------------------------------------
$isccPath = Find-ISCC
$issFile  = Join-Path $Root 'installer\ScreenSaverPack.iss'
$isccArgs = @('/Q', "/DAppVersion=$version")
if ($Sign) {
    if (-not $SignCommand) {
        $signtool = Find-SignTool
        $certArg  = if ($CertThumbprint) { "/sha1 $($CertThumbprint -replace '\s', '')" } else { '/a' }
        # $q and $f are replaced by Inno Setup (quote character / quoted file name)
        $SignCommand = '$q' + $signtool + '$q sign /fd sha256 /tr ' + $TimestampUrl + ' /td sha256 ' + $certArg + ' /d ScreenSaverPack $f'
    }
    $isccArgs += '/DSignToolName=ccsign'
    $isccArgs += "/Sccsign=$SignCommand"
    Write-Host "Signing with: $SignCommand"
}
$uninstDir = Join-Path $Root 'signed-uninstaller'
if ($PresignedUninstaller) {
    if ($Sign) { throw '-Sign and -PresignedUninstaller cannot be combined.' }
    New-Item -ItemType Directory -Force -Path $uninstDir | Out-Null
    # A signed copy uninst-....exe replaces the .e32 file the compiler looks for
    foreach ($exe in Get-ChildItem -LiteralPath $uninstDir -Filter 'uninst-*.exe') {
        $e32 = [IO.Path]::ChangeExtension($exe.FullName, '.e32')
        if ($OnWindows -and (Get-AuthenticodeSignature -LiteralPath $exe.FullName).Status -ne 'Valid') { continue }
        Copy-Item -LiteralPath $exe.FullName -Destination $e32 -Force
    }
    $isccArgs += '/DPresignedUninstaller'
}
$isccArgs += $issFile

Write-Host ''
Write-Host "Compiling ScreenSaverPack $version with $isccPath ..." -ForegroundColor Cyan
$started = Get-Date
& $isccPath @isccArgs
if ($LASTEXITCODE -ne 0) {
    if ($PresignedUninstaller) {
        $new = Get-ChildItem -LiteralPath $uninstDir -Filter 'uninst-*.e32' | Where-Object { $_.LastWriteTime -ge $started.AddSeconds(-5) } | Select-Object -First 1
        if ($new) {
            $exe = [IO.Path]::ChangeExtension($new.FullName, '.exe')
            Copy-Item -LiteralPath $new.FullName -Destination $exe -Force
            Write-Host ''
            Write-Host 'The uninstaller must be signed first:' -ForegroundColor Yellow
            Write-Host "   1. Sign      $exe"
            Write-Host '   2. Run the build again with -PresignedUninstaller'
            Write-Host '   3. Sign the setup in dist\ afterwards'
            exit 2
        }
    }
    throw "ISCC failed with exit code $LASTEXITCODE."
}

$setupName = "ScreenSaverPack-$version-Setup.exe"
$setup = Join-Path $Root (Join-Path 'dist' $setupName)
if (-not (Test-Path -LiteralPath $setup)) { throw "$setup was not created." }

# --- 3. Check, checksum, release notes ----------------------------------------
if ($Sign -and $OnWindows) {
    $sig = Get-AuthenticodeSignature -LiteralPath $setup
    if ($sig.Status -ne 'Valid') { throw "The setup is not validly signed: $($sig.Status) - $($sig.StatusMessage)" }
    Write-Host "Signature OK: $($sig.SignerCertificate.Subject)"
}
$setupHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $setup).Hash.ToLowerInvariant()

$rows = New-Object System.Collections.Generic.List[string]
foreach ($p in $payload.packages) {
    $arch = (@($p.scr) | ForEach-Object { $_.arch }) -join ', '
    $rows.Add("| [$($p.id)](https://github.com/$($p.repo)) | [$($p.version)](https://github.com/$($p.repo)/releases/tag/$($p.tag)) | $($p.description) | $arch | $($p.license) |")
}
$scrRows = New-Object System.Collections.Generic.List[string]
foreach ($p in $payload.packages) {
    foreach ($s in @($p.scr)) { $scrRows.Add("$($s.sha256)  $($s.arch)/$($s.file)") }
}

$template = [IO.File]::ReadAllText((Join-Path $Root 'docs\release-notes-template.md'))
$notes = $template.Replace('{{VERSION}}', $version).Replace('{{SETUP_FILE}}', $setupName).Replace('{{SETUP_SHA256}}', $setupHash)
$notes = $notes.Replace('{{COMPONENT_ROWS}}', ($rows -join "`n")).Replace('{{SCR_SHA256}}', ($scrRows -join "`n"))
$notesFile = Join-Path $Root (Join-Path 'dist' "ScreenSaverPack-$version-release-notes.md")
[IO.File]::WriteAllText($notesFile, $notes, $Utf8NoBom)

Write-Host ''
Write-Host "Setup:         $setup" -ForegroundColor Green
Write-Host "SHA-256:       $setupHash"
Write-Host "Release notes: $notesFile"
if ($PresignedUninstaller) {
    Write-Host 'Uninstaller embedded with its signature - now sign the setup itself.' -ForegroundColor Yellow
    Write-Warning 'Signing changes the SHA-256 of the setup: replace it in the release notes afterwards (Get-FileHash).'
}
elseif (-not $Sign) { Write-Warning 'Unsigned test build - use -Sign for a release.' }
