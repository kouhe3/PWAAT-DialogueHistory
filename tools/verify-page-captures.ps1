param(
    [string]$LogPath = (Join-Path $PSScriptRoot '..\work\game-run\BepInEx\LogOutput.log'),
    [string]$ExpectedKey = 'GS2/scenario/sc2_0_text_s.mdt|267|46547',
    [string]$NextKey = 'GS2/scenario/sc2_0_text_s.mdt|267|46565'
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $LogPath)) {
    Write-Output "FAIL=log_contains(CAPTURE key=$ExpectedKey)&&log_contains(CAPTURE key=$NextKey)&&ordered (log missing: $LogPath)"
    exit 1
}

$text = Get-Content -LiteralPath $LogPath -Raw -ErrorAction Stop
$expectedPattern = '\[PWAATDialogueHistory\] CAPTURE key=' + [regex]::Escape($ExpectedKey) + ' lines=1 chars=16(?: |$)'
$nextPattern = '\[PWAATDialogueHistory\] CAPTURE key=' + [regex]::Escape($NextKey) + ' lines=1 chars=6(?: |$)'
$expectedMatch = [regex]::Match($text, $expectedPattern)
$nextMatch = [regex]::Match($text, $nextPattern)
$ordered = $false
if ($expectedMatch.Success -and $nextMatch.Success) {
    $ordered = $expectedMatch.Index -lt $nextMatch.Index
}

Write-Output ("log={0} expected_key_present={1} next_key_present={2} ordered={3}" -f $LogPath, $expectedMatch.Success, $nextMatch.Success, $ordered)
if ($expectedMatch.Success -and $nextMatch.Success -and $ordered) {
    Write-Output "PASS=log_contains(CAPTURE key=$ExpectedKey)&&log_contains(CAPTURE key=$NextKey)&&ordered"
    exit 0
} else {
    Write-Output "FAIL=log_contains(CAPTURE key=$ExpectedKey)&&log_contains(CAPTURE key=$NextKey)&&ordered"
    exit 1
}
