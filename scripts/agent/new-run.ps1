# new-run.ps1 — Create a new agent run directory and initialize artifacts
param(
    [string]$GoalTitle = "Untitled Goal",
    [string]$Objective = "",
    [string]$Trigger = "manual",
    [string]$Actor = "director"
)

$ErrorActionPreference = "Stop"
$runId = "run-" + (Get-Date -Format "yyyyMMdd-HHmmss")
$runDir = Join-Path ".agent/runs" $runId

New-Item -ItemType Directory -Path $runDir -Force | Out-Null

# Run manifest
$manifest = @{
    run_id = $runId
    created_at = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss")
    repo = (Split-Path -Leaf (Get-Location))
    objective = $Objective
    trigger = $Trigger
    actor = $Actor
    command = ""
    run_dir = $runDir
    safety_mode = "strict"
}
$manifest | ConvertTo-Json -Depth 3 | Set-Content -Path (Join-Path $runDir "run-manifest.json")

# Initial status
$status = @{
    run_id = $runId
    repo = (Split-Path -Leaf (Get-Location))
    phase = "init"
    status = "pending"
    agents = @()
    files_changed = @()
    commands_run = @()
    verification = @{ passed = 0; failed = 0; skipped = 0; details = @() }
    review_verdict = "pending"
    signal_notifications = @()
    deepseek_verification = @{ verdict = "not_run"; ran = $false }
    next_action = "Record goal"
}
$status | ConvertTo-Json -Depth 3 | Set-Content -Path (Join-Path $runDir "status.json")

# Initial goal file
$dt = Get-Date -Format "yyyy-MM-ddTHH:mm:ss"
$goalLines = @()
$goalLines += "# Goal: $GoalTitle"
$goalLines += ""
$goalLines += "**Run ID:** $runId"
$goalLines += "**Created:** $dt"
$goalLines += "**Trigger:** $Trigger"
$goalLines += "**Actor:** $Actor"
$goalLines += ""
$goalLines += "## Objective"
$goalLines += ""
$goalLines += $Objective
$goalLines += ""
$goalLines += "## Constraints"
$goalLines += ""
$goalLines += "- No broad refactors"
$goalLines += "- No new dependencies without justification"
$goalLines += "- No public network exposure"
$goalLines += "- Follow review gate"
$goalLines += ""
$goalLines += "## Acceptance Criteria"
$goalLines += ""
$goalLines += "- [ ] TBD"
$goalLines += ""
$goalLines += "## Notes"
$goalLines += ""
$goalLines += "Run directory: " + $runDir
$nl = [System.Environment]::NewLine
($goalLines -join $nl) | Set-Content -Path (Join-Path $runDir "00-goal.md")

# Empty artifacts
$empty = ""
$empty | Set-Content -Path (Join-Path $runDir "01-plan.md")
$empty | Set-Content -Path (Join-Path $runDir "02-actions.md")
$empty | Set-Content -Path (Join-Path $runDir "03-verification.md")
$empty | Set-Content -Path (Join-Path $runDir "04-review.md")
$empty | Set-Content -Path (Join-Path $runDir "05-final.md")
$empty | Set-Content -Path (Join-Path $runDir "events.jsonl")
$empty | Set-Content -Path (Join-Path $runDir "commands.log")
$empty | Set-Content -Path (Join-Path $runDir "diff.patch")

Write-Output "RUN_ID=$runId"
Write-Output "RUN_DIR=$runDir"
