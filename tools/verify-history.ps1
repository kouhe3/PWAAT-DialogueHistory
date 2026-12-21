param(
    [string]$GameDir = (Join-Path $PSScriptRoot '..\work\game-run'),
    [string]$LogPath
)

$ErrorActionPreference = 'Stop'
$GameDir = [IO.Path]::GetFullPath($GameDir)
if (-not $LogPath) { $LogPath = Join-Path $GameDir 'BepInEx\LogOutput.log' }
if (-not (Test-Path -LiteralPath $LogPath)) {
    Write-Output "FAIL=log_contains(UI_OPEN)&&log_contains(UI_CLOSE)&&history_entries>=1 (log missing: $LogPath)"
    exit 1
}

$text = Get-Content -LiteralPath $LogPath -Raw -ErrorAction Stop
$openMatches = [regex]::Matches($text, '\[PWAATDialogueHistory\] UI_OPEN entries=(\d+)')
$closeMatches = [regex]::Matches($text, '\[PWAATDialogueHistory\] UI_CLOSE entries=(\d+)')
$maxEntries = 0
foreach ($m in $openMatches) {
    $n = [int]$m.Groups[1].Value
    if ($n -gt $maxEntries) { $maxEntries = $n }
}
$ordered = $false
if ($openMatches.Count -gt 0 -and $closeMatches.Count -gt 0) {
    $ordered = $openMatches[0].Index -lt $closeMatches[0].Index
}

Write-Output ("log={0} ui_open={1} ui_close={2} history_entries={3} ordered={4}" -f $LogPath, $openMatches.Count, $closeMatches.Count, $maxEntries, $ordered)
if ($openMatches.Count -ge 1 -and $closeMatches.Count -ge 1 -and $maxEntries -ge 1 -and $ordered) {
    Write-Output 'PASS=log_contains(UI_OPEN)&&log_contains(UI_CLOSE)&&history_entries>=1'
    exit 0
} else {
    Write-Output 'FAIL=log_contains(UI_OPEN)&&log_contains(UI_CLOSE)&&history_entries>=1'
    exit 1
}