#Requires -Version 5.1
[CmdletBinding()]
param([switch]$VerifyOnly)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$manifest = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'packages.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$packageDir = Join-Path $PSScriptRoot 'packages'
$files = @{}
foreach ($entry in $manifest) {
    $file = Join-Path $packageDir $entry.file
    if (!(Test-Path -LiteralPath $file -PathType Leaf) -or (Get-Item -LiteralPath $file).Length -ne $entry.bytes) {
        throw "Missing or incomplete $($entry.file). Run 'git lfs pull' in this checkout."
    }
    if ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $entry.sha256) {
        throw "SHA256 mismatch for $($entry.file). Nothing has been installed."
    }
    $files[$entry.id] = $file
    Write-Host "Verified $($entry.title) $($entry.version)"
}
if ($VerifyOnly) { return }

if ([Environment]::OSVersion.Platform -ne 'Win32NT' -or [Runtime.InteropServices.RuntimeInformation]::OSArchitecture -ne 'X64') {
    throw 'This kit requires Windows x64.'
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$programs = Join-Path $env:LOCALAPPDATA 'Programs'
[void][IO.Directory]::CreateDirectory($programs)

function Expand-Portable($Archive, $InstallDir, $Executable, $RequiredPaths) {
    if (!(Test-Path -LiteralPath $InstallDir)) {
        [IO.Compression.ZipFile]::ExtractToDirectory($Archive, $InstallDir)
    }
    $matches = @(Get-ChildItem -LiteralPath $InstallDir -Recurse -File -Filter $Executable)
    if ($matches.Count -ne 1) {
        throw "Expected exactly one '$Executable' in '$InstallDir'. Existing files were not overwritten."
    }
    foreach ($name in $RequiredPaths) {
        if (!(Test-Path -LiteralPath (Join-Path $matches[0].DirectoryName $name))) {
            throw "Missing $name in '$($matches[0].DirectoryName)'. Existing files were not overwritten."
        }
    }
    return $matches[0]
}

function Add-StartMenuShortcut($FileName, $Target) {
    $menu = [Environment]::GetFolderPath('Programs')
    $path = Join-Path $menu $FileName
    if (Test-Path -LiteralPath $path) { return }
    [void][IO.Directory]::CreateDirectory($menu)
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($path)
    $link.TargetPath = $Target.FullName
    $link.WorkingDirectory = $Target.DirectoryName
    $link.Save()
}

function Write-NewJson($Path, $Value) {
    if (!(Test-Path -LiteralPath $Path)) {
        [void][IO.Directory]::CreateDirectory((Split-Path -Parent $Path))
        $contents = $Value | ConvertTo-Json -Depth 8
        # CreateNew also guards against overwriting settings created by another process.
        $stream = [IO.File]::Open($Path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
        try {
            $bytes = [Text.Encoding]::UTF8.GetBytes($contents)
            $stream.Write($bytes, 0, $bytes.Length)
        } finally { $stream.Dispose() }
    }
}

$pob = Expand-Portable $files['pob2'] (Join-Path $programs 'PathOfBuildingCommunity-PoE2') 'Path of Building-PoE2.exe' @('Launch.lua', 'lua51.dll')
$pobt = Expand-Portable $files['pobt'] (Join-Path $programs 'POBT') 'POBT.exe' @('trs\zh-rCN')
$shortcutName = 'POBT - PoE2 ' + [char]0x4E2D + [char]0x6587 + [char]0x7248 + '.lnk'
Add-StartMenuShortcut $shortcutName $pobt
Add-StartMenuShortcut 'Path of Building - PoE2.lnk' $pob
Write-NewJson (Join-Path $env:APPDATA 'pobt\settings.json') ([ordered]@{
    poe1_dir=$null; poe2_dir=$pob.DirectoryName; game='Poe2'; language='zh-rCN'
    legacy=$false; github_proxy=$false; proxy='Auto'; proxy_address=''; mcp=$false
})
Write-NewJson (Join-Path $env:APPDATA 'com.huacnlee.pobt\storage.json') @{
    'market.realm' = '{"poe2":"poe2"}'
}

$priceCheck = Join-Path $programs 'Exiled Exchange 2\Exiled Exchange 2.exe'
if (!(Test-Path -LiteralPath $priceCheck -PathType Leaf)) {
    $result = Start-Process -FilePath $files['ee2'] -ArgumentList '/S' -WindowStyle Hidden -PassThru -Wait
    if ($result.ExitCode -ne 0 -or !(Test-Path -LiteralPath $priceCheck -PathType Leaf)) {
        throw "Exiled Exchange 2 installation was not verified (installer exit $($result.ExitCode))."
    }
}

$filterDir = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'My Games\Path of Exile 2'
[void][IO.Directory]::CreateDirectory($filterDir)
$filterFile = Join-Path $filterDir (Split-Path -Leaf $files['neversink'])
if (!(Test-Path -LiteralPath $filterFile)) {
    [IO.File]::Copy($files['neversink'], $filterFile)
} elseif ((Get-FileHash -LiteralPath $filterFile -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $files['neversink'] -Algorithm SHA256).Hash) {
    Write-Warning "Kept the existing filter at '$filterFile'; the kit's copy was not installed."
}
Write-Host 'Ready. Open POBT and Exiled Exchange 2 from Start; select the NeverSink filter in the game.'
