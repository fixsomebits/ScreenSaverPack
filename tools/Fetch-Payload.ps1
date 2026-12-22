# SPDX-License-Identifier: GPL-3.0-or-later
# ScreenSaverPack - Copyright (c) 2026 Markus Debus
# https://github.com/fixsomebits/ScreenSaverPack

<#
.SYNOPSIS
    Downloads the screen saver releases listed in packages.json, verifies them
    and unpacks them into the payload folder used by the installer.

.DESCRIPTION
    For every package in packages.json the script
      1. downloads the pinned release ZIP(s) from GitHub into downloads\
         (an existing file with the expected SHA-256 is reused),
      2. checks the SHA-256 of every ZIP against packages.json,
      3. extracts the .scr file (64-bit build) and the
         documentation files into payload\<Id>\,
      4. checks that each .scr is a PE file for the expected CPU and - on
         Windows - that its Authenticode signature is valid,
      5. writes payload\packages.iss (screen saver list for the installer),
         payload\descriptions.iss (their descriptions in all setup languages)
         and payload\payload.json (file list with SHA-256 for the release notes).

.PARAMETER UpdateHashes
    Writes the SHA-256 of the downloaded ZIPs into packages.json instead of
    checking them. Use this once after changing a version in packages.json.

.PARAMETER SkipSignatureCheck
    Does not check the Authenticode signatures of the .scr files.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\Fetch-Payload.ps1
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File tools\Fetch-Payload.ps1 -UpdateHashes
#>
[CmdletBinding()]
param(
    [switch]$UpdateHashes,
    [switch]$SkipSignatureCheck,
    [string]$Root = (Split-Path -Parent $PSScriptRoot)
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # Invoke-WebRequest is very slow with a progress bar in PowerShell 5.1
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.IO.Compression.FileSystem

$OnWindows   = ($PSVersionTable.PSEdition -eq 'Desktop') -or ((Get-Variable -Name IsWindows -ErrorAction SilentlyContinue) -and $IsWindows)
$ManifestPath = Join-Path $Root 'packages.json'
$DownloadDir  = Join-Path $Root 'downloads'
$PayloadDir   = Join-Path $Root 'payload'
$Utf8NoBom    = New-Object System.Text.UTF8Encoding($false)

function Get-Sha256([string]$Path) {
    (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
}

function Get-PeMachine([string]$Path) {
    $fs = [IO.File]::OpenRead($Path)
    try {
        $br = New-Object IO.BinaryReader($fs)
        if ($br.ReadUInt16() -ne 0x5A4D) { return 'no PE file' }
        $fs.Position = 0x3C
        $fs.Position = $br.ReadInt32()
        if ($br.ReadUInt32() -ne 0x00004550) { return 'no PE file' }
        switch ($br.ReadUInt16()) {
            0x014C  { return 'x86' }
            0x8664  { return 'x64' }
            0xAA64  { return 'arm64' }
            default { return 'unknown' }
        }
    } finally { $fs.Dispose() }
}

function Expand-ZipEntry([string]$ZipPath, [string]$EntryPath, [string]$Destination) {
    $zip = [IO.Compression.ZipFile]::OpenRead($ZipPath)
    try {
        $entry = $zip.Entries | Where-Object { ($_.FullName -replace '\\', '/') -eq $EntryPath } | Select-Object -First 1
        if (-not $entry) { throw "'$EntryPath' was not found in $(Split-Path -Leaf $ZipPath)." }
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Destination) | Out-Null
        [IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $Destination, $true)
    } finally { $zip.Dispose() }
}

function Test-Signature([string]$Path) {
    if ($SkipSignatureCheck) { return 'not checked' }
    if (-not $OnWindows) {
        Write-Warning "Signature of $(Split-Path -Leaf $Path) not checked (only possible on Windows)."
        return 'not checked'
    }
    $sig = Get-AuthenticodeSignature -LiteralPath $Path
    if ($sig.Status -ne 'Valid') {
        throw "Signature of $Path is not valid: $($sig.Status) - $($sig.StatusMessage)"
    }
    return $sig.SignerCertificate.GetNameInfo([Security.Cryptography.X509Certificates.X509NameType]::SimpleName, $false)
}

# --- Read the manifest ------------------------------------------------------
$ManifestText = [IO.File]::ReadAllText($ManifestPath)
$Manifest = $ManifestText | ConvertFrom-Json
$ManifestChanged = $false

New-Item -ItemType Directory -Force -Path $DownloadDir | Out-Null
if (Test-Path -LiteralPath $PayloadDir) { Remove-Item -LiteralPath $PayloadDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $PayloadDir | Out-Null

function ConvertTo-IssString([string]$Text) {
    # Strings for the Inno Setup preprocessor: no double quotes, no line breaks
    if ($Text -match '["\r\n]') { throw "Text must not contain double quotes or line breaks: $Text" }
    return '"' + $Text + '"'
}

$count = @($Manifest.packages).Count
$issLines = New-Object System.Collections.Generic.List[string]
$issLines.Add('; Generated by tools\Fetch-Payload.ps1 from packages.json - do not edit.')
$issLines.Add("#define PackVersion $(ConvertTo-IssString $Manifest.packVersion)")
$issLines.Add("#define SaverCount $count")
foreach ($name in 'SaverId', 'SaverComp', 'SaverVer', 'SaverUserData') {
    $issLines.Add("#dim $name[$count]")
}
# Languages of the setup: code in packages.json = name in installer\ScreenSaverPack.iss
$Languages = [ordered]@{
    en = 'english'
    cs = 'czech'
    da = 'danish'
    de = 'german'
    es = 'spanish'
    fi = 'finnish'
    fr = 'french'
    it = 'italian'
    nl = 'dutch'
    nb = 'norwegian'
    pl = 'polish'
    pt = 'portuguese'
    ru = 'russian'
    sv = 'swedish'
    uk = 'ukrainian'
}
$descLines = New-Object System.Collections.Generic.List[string]
$descLines.Add('; Generated by tools\Fetch-Payload.ps1 from packages.json - do not edit.')
$index = 0
$payloadInfo = @()

foreach ($pkg in $Manifest.packages) {
    Write-Host ''
    Write-Host "== $($pkg.id) $($pkg.version) ($($pkg.repo) $($pkg.tag))" -ForegroundColor Cyan

    # --- 1./2. Download and verify the release ZIP(s) -----------------------
    $zipPaths = @{}
    foreach ($asset in $pkg.assets) {
        $zipPath = Join-Path $DownloadDir $asset.name
        $expected = ([string]$asset.sha256).ToLowerInvariant()
        $haveValid = (Test-Path -LiteralPath $zipPath) -and (-not $UpdateHashes) -and ((Get-Sha256 $zipPath) -eq $expected)
        if ($haveValid) {
            Write-Host "   cached     $($asset.name)"
        } else {
            $url = "https://github.com/$($pkg.repo)/releases/download/$($pkg.tag)/$($asset.name)"
            Write-Host "   download   $url"
            $tmp = "$zipPath.part"
            Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing
            Move-Item -LiteralPath $tmp -Destination $zipPath -Force
        }
        $actual = Get-Sha256 $zipPath
        if ($UpdateHashes) {
            if ($actual -ne $expected) {
                $pattern = '("name"\s*:\s*"' + [regex]::Escape($asset.name) + '"\s*,\s*"sha256"\s*:\s*")[0-9a-fA-F]*(")'
                if (-not [regex]::IsMatch($ManifestText, $pattern)) { throw "Could not find the sha256 entry of $($asset.name) in packages.json." }
                $ManifestText = [regex]::Replace($ManifestText, $pattern, ('${1}' + $actual + '${2}'))
                $ManifestChanged = $true
                Write-Host "   sha256     $actual (updated)" -ForegroundColor Yellow
            }
        } elseif ($actual -ne $expected) {
            throw "SHA-256 mismatch for $($asset.name):`n   expected $expected`n   actual   $actual`nRun with -UpdateHashes only if the new file is really the one you want."
        } else {
            Write-Host "   sha256 OK  $actual"
        }
        $zipPaths[$asset.name] = $zipPath
    }

    # --- 3./4. Extract and check the screen saver files ---------------------
    $pkgDir = Join-Path $PayloadDir $pkg.id
    $scrInfo = @()
    foreach ($arch in @('x64')) {          # releases are 64-bit only
        $src = $pkg.scr.PSObject.Properties[$arch]
        if (-not $src) { continue }
        $dest = Join-Path $pkgDir (Join-Path $arch "$($pkg.id).scr")
        Expand-ZipEntry $zipPaths[$src.Value.asset] $src.Value.path $dest
        $machine = Get-PeMachine $dest
        if ($machine -ne $arch) { throw "$($src.Value.path) is $machine, expected $arch." }
        $signer = Test-Signature $dest
        $hash = Get-Sha256 $dest
        Write-Host ("   {0,-4} scr   {1}  signer: {2}" -f $arch, $hash, $signer)
        $scrInfo += [pscustomobject]@{ arch = $arch; file = "$($pkg.id).scr"; sha256 = $hash; signer = $signer }
    }
    if (-not ($scrInfo | Where-Object { $_.arch -eq 'x64' })) { throw "$($pkg.id): an x64 build is required." }

    foreach ($doc in $pkg.docs) {
        $leaf = Split-Path -Leaf $doc.path
        Expand-ZipEntry $zipPaths[$doc.asset] $doc.path (Join-Path $pkgDir (Join-Path 'docs' $leaf))
    }

    if ($pkg.component -notmatch '^[a-z][a-z0-9_]*$') { throw "$($pkg.id): component must be lower case letters/digits." }
    $issLines.Add("#define SaverId[$index] $(ConvertTo-IssString $pkg.id)")
    $issLines.Add("#define SaverComp[$index] $(ConvertTo-IssString $pkg.component)")
    $issLines.Add("#define SaverVer[$index] $(ConvertTo-IssString $pkg.version)")
    foreach ($code in $Languages.Keys) {
        $text = [string]$pkg.description.$code
        if (-not $text) { throw "$($pkg.id): description '$code' is missing in packages.json." }
        if ($text -match '[\r\n]') { throw "$($pkg.id): description '$code' must not contain line breaks." }
        $descLines.Add("$($Languages[$code]).Desc_$($pkg.component)=$($text.Replace('%', '%%'))")
    }
    $issLines.Add("#define SaverUserData[$index] $(ConvertTo-IssString (@($pkg.userData) -join '|'))")
    $index++
    $payloadInfo += [pscustomobject]@{
        id = $pkg.id; component = $pkg.component; version = $pkg.version; tag = $pkg.tag
        repo = $pkg.repo; license = $pkg.license; description = $pkg.description.en; scr = $scrInfo
    }
}

# --- 5. Files for the installer and the release notes -----------------------
# UTF-8 with BOM, so that Inno Setup reads the texts correctly
[IO.File]::WriteAllLines((Join-Path $PayloadDir 'descriptions.iss'), $descLines, (New-Object System.Text.UTF8Encoding($true)))
[IO.File]::WriteAllLines((Join-Path $PayloadDir 'packages.iss'), $issLines, (New-Object System.Text.UTF8Encoding($true)))
$json = ConvertTo-Json -InputObject @{ packVersion = $Manifest.packVersion; packages = $payloadInfo } -Depth 6
[IO.File]::WriteAllText((Join-Path $PayloadDir 'payload.json'), $json, $Utf8NoBom)

if ($ManifestChanged) {
    [IO.File]::WriteAllText($ManifestPath, $ManifestText, $Utf8NoBom)
    Write-Host ''
    Write-Host 'packages.json updated with the new SHA-256 values - please review and commit it.' -ForegroundColor Yellow
}

Write-Host ''
Write-Host "Payload ready in $PayloadDir" -ForegroundColor Green
