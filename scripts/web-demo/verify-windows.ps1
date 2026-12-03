param([Parameter(Mandatory)][string]$Archive)
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:RUNNER_TEMP 'TaxiGo extracted demo'
$stdout = Join-Path $env:RUNNER_TEMP 'TaxiGo-demo-output.txt'
$stderr = Join-Path $env:RUNNER_TEMP 'TaxiGo-demo-errors.txt'
Expand-Archive -LiteralPath $Archive -DestinationPath $root
$process = Start-Process -FilePath $env:ComSpec -ArgumentList '/c START-TAXIGO.bat' `
    -WorkingDirectory $root -RedirectStandardOutput $stdout -RedirectStandardError $stderr -PassThru
try {
    $base = $null
    for ($i = 0; $i -lt 70; $i++) {
        [string]$text = Get-Content -LiteralPath $stdout -Raw
        $result = [regex]::Match($text, 'http://127\.0\.0\.1:[0-9]+')
        if ($result.Success) {
            $base = $result.Value
            break
        }
        if ($process.HasExited) { throw 'START-TAXIGO.bat exited before the server was ready.' }
        Start-Sleep -Milliseconds 500
    }
    if (-not $base) { throw 'START-TAXIGO.bat did not report a local server address.' }

    foreach ($app in @('passenger', 'driver')) {
        $page = Invoke-WebRequest -Uri "$base/$app/" -TimeoutSec 10
        if ($page.Content -notmatch ('<base href="/' + $app + '/">')) {
            throw "$app root contains the wrong web application."
        }
        $wasm = Invoke-WebRequest -Uri "$base/$app/canvaskit/canvaskit.wasm" -Method Head -TimeoutSec 10
        if ($wasm.Headers['Content-Type'] -ne 'application/wasm') {
            throw "CanvasKit MIME type is invalid for $app."
        }
        Invoke-WebRequest -Uri "$base/$app/main.dart.js" -Method Head -TimeoutSec 10 | Out-Null
    }
    $admin = Invoke-WebRequest -Uri "$base/" -TimeoutSec 10
    if ($admin.Content -notmatch 'Operations overview') { throw 'Admin dashboard failed to render.' }
    $overview = Invoke-RestMethod -Uri "$base/api/overview" -TimeoutSec 10
    if ($overview.mode -ne 'simulation' -or $overview.rides.Count -lt 1) {
        throw 'Admin simulation data is unavailable.'
    }

    $chrome = $null
    $port = [uri]$base
    for ($i = 0; $i -lt 40; $i++) {
        $chrome = Get-CimInstance Win32_Process -Filter "Name = 'chrome.exe'" |
            Where-Object {
                $_.CommandLine -match '--new-window' -and
                $_.CommandLine.Contains("$base/passenger/") -and
                $_.CommandLine.Contains("$base/driver/") -and
                $_.CommandLine -match ([regex]::Escape("$base/") + '"?(?:\s|$)')
            } | Select-Object -First 1
        if ($chrome) { break }
        Start-Sleep -Milliseconds 500
    }
    if (-not $chrome) { throw "Chrome was not launched with three tabs on port $($port.Port)." }
    Write-Output 'Windows ZIP started successfully and opened all three applications in Chrome.'
} finally {
    if (-not $process.HasExited) { taskkill /PID $process.Id /T /F | Out-Null }
    Get-Content -LiteralPath $stdout
    Get-Content -LiteralPath $stderr
}
