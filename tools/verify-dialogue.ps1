param(
    [string]$GameDir = (Join-Path $PSScriptRoot '..\work\game-run'),
    [string]$LogPath
)

$ErrorActionPreference = 'Stop'
$GameDir = [IO.Path]::GetFullPath($GameDir)
if (-not $LogPath) { $LogPath = Join-Path $GameDir 'BepInEx\LogOutput.log' }
if (-not (Test-Path -LiteralPath $LogPath)) {
    Write-Output "FAIL=log_contains(CAPTURE)&&captured_lines>=1 (log missing: $LogPath)"
    exit 1
}

$text = Get-Content -LiteralPath $LogPath -Raw -ErrorAction Stop
$matches = [regex]::Matches($text, '\[PWAATDialogueHistory\] CAPTURE[^\r\n]*')
$valid = 0
foreach ($m in $matches) {
    $line = $m.Value
    $lm = [regex]::Match($line, 'lines=(\d+)')
    if (-not $lm.Success) { continue }
    $n = [int]$lm.Groups[1].Value
    if ($n -lt 1) { continue }
    $tm = [regex]::Match($line, 'text=(.*)$')
    if ($tm.Success -and [string]::IsNullOrWhiteSpace($tm.Groups[1].Value)) { continue }
    $valid++
}

Write-Output ("log={0} captures={1} valid_captures={2}" -f $LogPath, $matches.Count, $valid)
if ($valid -ge 1) {
    Write-Output 'PASS=log_contains(CAPTURE)&&captured_lines>=1'
    exit 0
} else {
    Write-Output 'FAIL=log_contains(CAPTURE)&&captured_lines>=1'
    exit 1
}