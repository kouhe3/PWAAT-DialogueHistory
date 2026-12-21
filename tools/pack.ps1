param(
    [string]$Version = '0.2.0',
    [string]$GameDir = 'C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy',
    [string]$BepInExZip = (Join-Path $PSScriptRoot '..\work\vendor\BepInEx_win_x86_5.4.23.5.zip'),
    [string]$OutDir = (Join-Path $PSScriptRoot '..\work\dist')
)

$ErrorActionPreference = 'Stop'
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$out = [IO.Path]::GetFullPath($OutDir)
$stage = Join-Path $out 'stage'
$extract = Join-Path $out 'bepinex-extract'
$zipPath = Join-Path $out ("PWAAT-DialogueHistory-v{0}.zip" -f $Version)
$expectedBepInExSha = '37651c79e40d6f909572a4f461ac25350bb3ef8fe7fbd29f1aa8791a33b84c82'

if (-not (Test-Path -LiteralPath $BepInExZip)) { throw "BepInEx zip not found: $BepInExZip" }
$actualBepInExSha = (Get-FileHash -LiteralPath $BepInExZip -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actualBepInExSha -ne $expectedBepInExSha) {
    throw "BepInEx zip sha256 mismatch: expected $expectedBepInExSha actual $actualBepInExSha"
}

& (Join-Path $PSScriptRoot 'build.ps1') -GameDir $GameDir -BepInExCoreDir (Join-Path $repo 'work\game-run\BepInEx\core') -OutDir (Join-Path $repo 'work\build')
if ($LASTEXITCODE -ne 0) { throw "Plugin build failed" }

if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force }
if (Test-Path -LiteralPath $extract) { Remove-Item -LiteralPath $extract -Recurse -Force }
New-Item -ItemType Directory -Force -Path $stage | Out-Null
New-Item -ItemType Directory -Force -Path $extract | Out-Null

Expand-Archive -LiteralPath $BepInExZip -DestinationPath $extract -Force

$payload = Join-Path $stage 'payload'
$coreDst = Join-Path $payload 'BepInEx\core'
$pluginsDst = Join-Path $payload 'BepInEx\plugins'
New-Item -ItemType Directory -Force -Path $coreDst | Out-Null
New-Item -ItemType Directory -Force -Path $pluginsDst | Out-Null

Copy-Item -LiteralPath (Join-Path $extract 'winhttp.dll') -Destination (Join-Path $payload 'winhttp.dll') -Force
Copy-Item -LiteralPath (Join-Path $extract 'doorstop_config.ini') -Destination (Join-Path $payload 'doorstop_config.ini') -Force
$coreFiles = Get-ChildItem -LiteralPath (Join-Path $extract 'BepInEx\core') -Filter '*.dll' -File | Sort-Object Name
foreach ($file in $coreFiles) {
    Copy-Item -LiteralPath $file.FullName -Destination (Join-Path $coreDst $file.Name) -Force
}
Copy-Item -LiteralPath (Join-Path $repo 'work\build\PWAATDialogueHistory.dll') -Destination (Join-Path $pluginsDst 'PWAATDialogueHistory.dll') -Force

$filesList = New-Object System.Collections.Generic.List[string]
$filesList.Add('winhttp.dll')
$filesList.Add('doorstop_config.ini')
foreach ($file in $coreFiles) { $filesList.Add('BepInEx\core\' + $file.Name) }
$filesList.Add('BepInEx\plugins\PWAATDialogueHistory.dll')
$filesListPath = Join-Path $payload 'files.txt'
[IO.File]::WriteAllText($filesListPath, (($filesList -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding($false)))

$batSrc = Join-Path $repo 'packaging\PWAAT-DialogueHistory.bat'
$batDst = Join-Path $stage 'PWAAT-DialogueHistory.bat'
$batText = [IO.File]::ReadAllText($batSrc, [Text.Encoding]::ASCII)
$batText = $batText -replace "`r`n", "`n"
$batText = $batText -replace "`n", "`r`n"
[IO.File]::WriteAllText($batDst, $batText, [Text.Encoding]::ASCII)
Copy-Item -LiteralPath (Join-Path $repo 'packaging\README.txt') -Destination (Join-Path $stage 'README.txt') -Force
Copy-Item -LiteralPath (Join-Path $repo 'LICENSE') -Destination (Join-Path $stage 'LICENSE') -Force

$hashLines = New-Object System.Collections.Generic.List[string]
$allFiles = Get-ChildItem -LiteralPath $stage -Recurse -File | Where-Object { $_.Name -ne 'SHA256SUMS.txt' } | Sort-Object FullName
foreach ($file in $allFiles) {
    $rel = $file.FullName.Substring($stage.Length + 1).Replace('\', '/')
    $hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
    $hashLines.Add("$hash *$rel")
}
$sumsPath = Join-Path $stage 'SHA256SUMS.txt'
[IO.File]::WriteAllText($sumsPath, (($hashLines -join "`n") + "`n"), (New-Object System.Text.UTF8Encoding($false)))

if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }
Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zipPath -Force
$zipHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
Write-Output "PACKED $zipPath ($([IO.FileInfo]::new($zipPath).Length) bytes)"
Write-Output "ZIP_SHA256=$zipHash"
Write-Output ("PAYLOAD_FILES={0}" -f $filesList.Count)
