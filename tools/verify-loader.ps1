param(
    [string]$GameDir = (Join-Path $PSScriptRoot '..\work\game-run'),
    [int]$TimeoutSec = 40,
    [int]$AliveSec = 8,
    [switch]$DisablePlugin
)

$ErrorActionPreference = 'Stop'
$GameDir = [IO.Path]::GetFullPath($GameDir)
$exe = Join-Path $GameDir 'PWAAT.exe'
$logPath = Join-Path $GameDir 'BepInEx\LogOutput.log'
$pluginDir = Join-Path $GameDir 'BepInEx\plugins'
$pluginPath = Join-Path $pluginDir 'PWAATDialogueHistory.dll'
$disabledPath = "$pluginPath.disabled"
$renamed = $false
$proc = $null

function Stop-GameProcess {
    param($Process)
    if ($null -ne $Process) {
        try {
            if (-not $Process.HasExited) {
                Stop-Process -Id $Process.Id -Force -ErrorAction SilentlyContinue
                $Process.WaitForExit(3000) | Out-Null
            }
        } catch {}
    }
}

try {
    if (-not (Test-Path -LiteralPath $exe)) { throw "PWAAT.exe not found: $exe" }
    if (-not (Test-Path -LiteralPath $pluginPath) -and -not (Test-Path -LiteralPath $disabledPath)) {
        throw "Probe plugin not found: $pluginPath"
    }
    $existing = Get-Process -Name 'PWAAT' -ErrorAction SilentlyContinue
    if ($existing) { throw "A PWAAT process is already running (pid $($existing.Id -join ',')). Close it before running this check." }

    if ($DisablePlugin -and (Test-Path -LiteralPath $pluginPath)) {
        Move-Item -LiteralPath $pluginPath -Destination $disabledPath -Force
        $renamed = $true
    }

    Remove-Item -LiteralPath $logPath -ErrorAction SilentlyContinue
    $proc = Start-Process -FilePath $exe -WorkingDirectory $GameDir -PassThru

    $deadline = (Get-Date).AddSeconds($TimeoutSec)
    $logText = ''
    while ((Get-Date) -lt $deadline) {
        Start-Sleep -Milliseconds 500
        if ($proc.HasExited) { break }
        if (Test-Path -LiteralPath $logPath) {
            try { $logText = Get-Content -LiteralPath $logPath -Raw -ErrorAction Stop } catch { $logText = '' }
            if ($logText -match 'Chainloader startup complete') { break }
        }
    }

    if (-not $proc.HasExited) {
        Start-Sleep -Seconds $AliveSec
    }
    $alive = -not $proc.HasExited
    try { $logText = Get-Content -LiteralPath $logPath -Raw -ErrorAction SilentlyContinue } catch { $logText = '' }

    $hasLoaded = $logText -match '\[PWAATDialogueHistory\] LOADED'
    $hasPatched = $logText -match '\[PWAATDialogueHistory\] PATCHED'
    $hasStartup = $logText -match 'Chainloader startup complete'
    $passed = $hasLoaded -and $alive -and $hasStartup

    Write-Output ("log_exists={0} chainloader_started={1} loaded={2} patched={3} process_alive_after_{4}s={5}" -f (Test-Path -LiteralPath $logPath), $hasStartup, $hasLoaded, $hasPatched, $AliveSec, $alive)
    if ($passed) {
        Write-Output 'PASS=log_contains(LOADED)&&process_alive'
        exit 0
    } else {
        Write-Output 'FAIL=log_contains(LOADED)&&process_alive'
        exit 1
    }
}
finally {
    Stop-GameProcess -Process $proc
    if ($renamed -and (Test-Path -LiteralPath $disabledPath)) {
        Move-Item -LiteralPath $disabledPath -Destination $pluginPath -Force
    }
}