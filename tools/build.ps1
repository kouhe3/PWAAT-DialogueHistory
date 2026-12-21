param(
    [string]$GameDir = 'C:\GEIMU\Phoenix Wright - Ace Attorney Trilogy',
    [string]$BepInExCoreDir = (Join-Path $PSScriptRoot '..\work\game-run\BepInEx\core'),
    [string]$OutDir = (Join-Path $PSScriptRoot '..\work\build'),
    [string]$CscPath = 'C:\Windows\Microsoft.NET\Framework\v4.0.30319\csc.exe'
)

$ErrorActionPreference = 'Stop'
$srcDir = Join-Path $PSScriptRoot '..\src\PWAATDialogueHistory'
$managed = Join-Path ([IO.Path]::GetFullPath($GameDir)) 'PWAAT_Data\Managed'
$core = [IO.Path]::GetFullPath($BepInExCoreDir)
$out = [IO.Path]::GetFullPath($OutDir)
New-Item -ItemType Directory -Force -Path $out | Out-Null

if (-not (Test-Path -LiteralPath $CscPath)) { throw "csc.exe not found: $CscPath" }
if (-not (Test-Path -LiteralPath $managed)) { throw "Managed directory not found: $managed" }
if (-not (Test-Path -LiteralPath $core)) { throw "BepInEx core directory not found: $core" }

$refs = @(
    (Join-Path $managed 'UnityEngine.dll'),
    (Join-Path $managed 'UnityEngine.CoreModule.dll'),
    (Join-Path $managed 'UnityEngine.UI.dll'),
    (Join-Path $managed 'UnityEngine.UIModule.dll'),
    (Join-Path $managed 'UnityEngine.TextRenderingModule.dll'),
    (Join-Path $managed 'UnityEngine.IMGUIModule.dll'),
    (Join-Path $managed 'Assembly-CSharp.dll'),
    (Join-Path $managed 'Assembly-CSharp-firstpass.dll'),
    (Join-Path $core 'BepInEx.dll'),
    (Join-Path $core '0Harmony.dll')
)
foreach ($ref in $refs) {
    if (-not (Test-Path -LiteralPath $ref)) { throw "Reference not found: $ref" }
}
$sources = Get-ChildItem -LiteralPath $srcDir -Filter '*.cs' -File | Sort-Object Name | ForEach-Object { $_.FullName }
if (-not $sources -or $sources.Count -eq 0) { throw "No source files in $srcDir" }

$outDll = Join-Path $out 'PWAATDialogueHistory.dll'
$argsList = @('/nologo', '/target:library', '/codepage:65001', '/optimize+', "/out:$outDll")
foreach ($ref in $refs) { $argsList += "/r:$ref" }
foreach ($src in $sources) { $argsList += $src }

& $CscPath @argsList
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Write-Output "BUILT $outDll ($([IO.FileInfo]::new($outDll).Length) bytes)"