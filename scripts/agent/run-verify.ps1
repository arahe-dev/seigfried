# run-verify.ps1 — Run safe verification commands
param(
    [string]$RunDir = "",
    [switch]$NoMutate,
    [switch]$SkipLong
)

$ErrorActionPreference = "Continue"
$reportDir = ".agent/reports"
if (-not (Test-Path $reportDir)) { New-Item -ItemType Directory -Path $reportDir -Force | Out-Null }

if ($RunDir -eq "") {
    $latest = Get-ChildItem -Path ".agent/runs" -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
    if ($latest) { $RunDir = $latest.FullName } else { $RunDir = ".agent/runs/verify-manual" }
}

if (-not (Test-Path $RunDir)) {
    New-Item -ItemType Directory -Path $RunDir -Force | Out-Null
}

$passed = @()
$failed = @()
$skipped = @()
$results = @()

function Run-Cmd {
    param($Name, $Command)
    Write-Output "--- $Name ---"
    Write-Output "  Command: $Command"
    try {
        $out = Invoke-Expression $Command 2>&1
        $exitCode = $LASTEXITCODE
        if ($exitCode -eq 0) {
            $script:passed += $Name
            $script:results += @{ name = $Name; status = "pass"; output = ($out | Out-String) }
            Write-Output "  PASS"
        }
        else {
            $script:failed += $Name
            $script:results += @{ name = $Name; status = "fail"; output = ($out | Out-String) }
            Write-Output "  FAIL (exit code: $exitCode)"
        }
    }
    catch {
        $script:failed += $Name
        $script:results += @{ name = $Name; status = "fail"; output = $_.Exception.Message }
        Write-Output "  FAIL (exception: $($_.Exception.Message))"
    }
}

Write-Output "=== Verification ==="
Write-Output "Run: $RunDir"
Write-Output ""

# Always run JSON check
Run-Cmd "JSON Check" "powershell -NoProfile -File scripts/agent/check-json.ps1"

# Always run PowerShell syntax check
Run-Cmd "PowerShell Syntax" "powershell -NoProfile -File scripts/agent/check-powershell.ps1"

# Repo-specific commands from config
$configFile = ".agent/config.json"
if (Test-Path $configFile) {
    $config = Get-Content $configFile -Raw | ConvertFrom-Json
    foreach ($cmd in $config.safe_commands) {
        if ($NoMutate -and $cmd -match "cargo build|cargo test|npm run build") {
            $skipped += "$cmd (NoMutate)"
            Write-Output "--- SKIP: $cmd (NoMutate) ---"
            continue
        }
        if ($SkipLong -and $cmd -match "cargo build --release|cargo test") {
            $skipped += "$cmd (SkipLong)"
            Write-Output "--- SKIP: $cmd (SkipLong) ---"
            continue
        }
        Run-Cmd $cmd $cmd
    }
}

# Git status check
Run-Cmd "Git Status" "git status --short"

# Generate verification report
$runName = Split-Path -Leaf $RunDir
$dt = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$reportLines = @()
$reportLines += "# Verification Report"
$reportLines += ""
$reportLines += "**Run ID:** $runName"
$reportLines += "**Date:** $dt"
$reportLines += ""
$reportLines += "## Summary"
$reportLines += ""
$reportLines += "- Passed: $($passed.Count)"
$reportLines += "- Failed: $($failed.Count)"
$reportLines += "- Skipped: $($skipped.Count)"
$reportLines += ""
$reportLines += "## Results"
$reportLines += ""
foreach ($r in $results) {
    $reportLines += "### $($r.name)"
    $reportLines += ""
    $reportLines += "**Status:** $($r.status)"
    $reportLines += ""
    $reportLines += '```'
    $reportLines += $r.output
    $reportLines += '```'
    $reportLines += ""
}

$nl = [System.Environment]::NewLine
$reportPath = Join-Path $reportDir "latest-verification.md"
($reportLines -join $nl) | Set-Content -Path $reportPath

# Also save to run dir
$runReportPath = Join-Path $RunDir "03-verification.md"
($reportLines -join $nl) | Set-Content -Path $runReportPath

Write-Output ""
Write-Output "=== Verification Complete ==="
Write-Output "Passed: $($passed.Count) Failed: $($failed.Count) Skipped: $($skipped.Count)"
Write-Output "Report: $reportPath"

if ($failed.Count -gt 0) {
    Write-Output ""
    Write-Output "FAILED COMMANDS:"
    $failed | ForEach-Object { Write-Output "  - $_" }
}

# Record event
$eventScript = Join-Path "scripts/agent" "write-run-event.ps1"
if (Test-Path $eventScript) {
    $evtMsg = "Verification: $($passed.Count) passed, $($failed.Count) failed, $($skipped.Count) skipped"
    & $eventScript -RunDir $RunDir -Type "verify" -Message $evtMsg
}
