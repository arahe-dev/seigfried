# run-status.ps1 — Summarize current state
param(
    [switch]$Verbose
)

$ErrorActionPreference = "Continue"

Write-Output "=== Agent Framework Status ==="
Write-Output ""

# State
$stateFile = ".agent/state.json"
if (Test-Path $stateFile) {
    $state = Get-Content $stateFile -Raw | ConvertFrom-Json
    Write-Output "--- Current State ---"
    Write-Output "  Goal: $($state.objective)"
    Write-Output "  Status: $($state.status)"
    Write-Output "  Phase: $($state.current_phase)"
    Write-Output "  Review Required: $($state.review_required)"
    Write-Output "  Last Run: $($state.last_run_id)"
    if ($state.blockers.Count -gt 0) {
        Write-Output "  BLOCKERS:"
        $state.blockers | ForEach-Object { Write-Output "    - $_" }
    }
}
else {
    Write-Output "  No state file found. Run 'goal' to start."
}

Write-Output ""

# Latest run
$latestRun = Get-ChildItem -Path ".agent/runs" -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
if ($latestRun) {
    Write-Output "--- Latest Run ---"
    Write-Output "  Run ID: $($latestRun.Name)"
    Write-Output "  Dir: $($latestRun.FullName)"

    $statusFile = Join-Path $latestRun.FullName "status.json"
    if (Test-Path $statusFile) {
        $runStatus = Get-Content $statusFile -Raw | ConvertFrom-Json
        Write-Output "  Phase: $($runStatus.phase)"
        Write-Output "  Status: $($runStatus.status)"
        Write-Output "  Review Verdict: $($runStatus.review_verdict)"
        Write-Output "  Next Action: $($runStatus.next_action)"

        $verif = $runStatus.verification
        if ($verif) {
            Write-Output "  Verification: $($verif.passed) passed, $($verif.failed) failed, $($verif.skipped) skipped"
        }
    }

    # Check artifacts
    Write-Output ""
    Write-Output "  Artifacts:"
    @("00-goal.md", "01-plan.md", "02-actions.md", "03-verification.md", "04-review.md", "05-final.md",
      "events.jsonl", "commands.log", "diff.patch", "status.json", "run-manifest.json") | ForEach-Object {
        $exists = Test-Path (Join-Path $latestRun.FullName $_)
        $mark = if ($exists) { "+" } else { "-" }
        $size = if ($exists) { (Get-Item (Join-Path $latestRun.FullName $_)).Length } else { 0 }
        Write-Output "    $mark $_ ($size bytes)"
    }
}

Write-Output ""

# Reports
Write-Output "--- Reports ---"
Get-ChildItem -Path ".agent/reports" -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Output "  $($_.Name)"
}

Write-Output ""

# Signal status
$signalLog = ".agent/reports/signal-notification-log.md"
if (Test-Path $signalLog) {
    Write-Output "--- Signal Notifications ---"
    Write-Output "  Log: $signalLog"
}

# DeepSeek status
$deepseekReport = ".agent/reports/deepseek-v4-flash-verification.json"
if (Test-Path $deepseekReport) {
    Write-Output "--- DeepSeek Verification ---"
    Write-Output "  Report: $deepseekReport"
}
else {
    Write-Output "--- DeepSeek Verification ---"
    Write-Output "  Not yet run."
}

if ($Verbose) {
    Write-Output ""
    Write-Output "--- Config ---"
    if (Test-Path ".agent/config.json") {
        Get-Content ".agent/config.json" | Write-Output
    }
}
