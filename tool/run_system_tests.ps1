# System tests (T-174): runs every flow in integration_test/ on a device or
# emulator against a running backend, one file after the other, and writes the
# CHECK lines of each into build/system-test/report.txt.
#
#   .\tool\run_system_tests.ps1 -Email <trader e-mail> -Password <password>
#     [-Device emulator-5554] [-Only auth_flow,community] [-Repeat 2]
#     [-Defines "API_BASE_URL=http://10.0.2.2:8080/api/v1"]
#
# Needs the backend (DB with the trader's account) and the emulator up first.
# Exit code 1 when any file fails.

param(
  [Parameter(Mandatory = $true)][string]$Email,
  [Parameter(Mandatory = $true)][string]$Password,
  [string]$Device = 'emulator-5554',
  [string[]]$Only = @(),
  [int]$Repeat = 1,
  [string[]]$Defines = @()
)

$ErrorActionPreference = 'Stop'
# Flutter prints UTF-8 (the CHECK lines hold a long dash).
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$flows = @(
  'real_backend',
  'auth_flow',
  'watchlist_alerts',
  'plan_journal',
  'community',
  'account_billing_ai',
  'trade_flow'
)
if ($Only.Count -gt 0) { $flows = $flows | Where-Object { $Only -contains $_ } }

$outDir = Join-Path $root 'build\system-test'
New-Item -ItemType Directory -Force $outDir | Out-Null
$report = Join-Path $outDir 'report.txt'
"System tests $(Get-Date -Format 'yyyy-MM-dd HH:mm') on $Device" | Out-File $report -Encoding utf8

$extra = @()
foreach ($d in $Defines) { $extra += "--dart-define=$d" }

$failed = @()
for ($run = 1; $run -le $Repeat; $run++) {
  foreach ($flow in $flows) {
    $file = "integration_test/${flow}_test.dart"
    $log = Join-Path $outDir "$flow-run$run.log"
    Write-Host "== run $run - $flow"
    # Windows PowerShell turns a redirected stderr line of a native program into
    # an error: with 'Stop' a harmless Gradle warning would end the run.
    $ErrorActionPreference = 'Continue'
    & flutter test $file -d $Device `
      "--dart-define=LOGIN_EMAIL=$Email" `
      "--dart-define=LOGIN_PASSWORD=$Password" @extra *> $log
    $ok = $LASTEXITCODE -eq 0
    $ErrorActionPreference = 'Stop'
    $checks = @(Select-String -Path $log -Pattern 'CHECK:(OK|FAIL)' | ForEach-Object {
      $_.Line.Substring($_.Line.IndexOf('CHECK:'))
    })
    $status = if ($ok) { 'PASS' } else { 'FAIL' }
    "`n[$status] run $run - $flow ($($checks.Count) checks)" | Out-File $report -Append -Encoding utf8
    $checks | Out-File $report -Append -Encoding utf8
    Write-Host "   $status ($($checks.Count) checks) - log $log"
    if (-not $ok) { $failed += "run $run - $flow" }
  }
}

if ($failed.Count -gt 0) {
  "`nFAILED: $($failed -join '; ')" | Out-File $report -Append -Encoding utf8
  Write-Host "FAILED: $($failed -join '; ')" -ForegroundColor Red
  Write-Host "Report: $report"
  exit 1
}
"`nALL PASSED" | Out-File $report -Append -Encoding utf8
Write-Host 'ALL PASSED' -ForegroundColor Green
Write-Host "Report: $report"
