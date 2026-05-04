# run-goal.ps1 — Create a new run and record a goal
param(
    [Parameter(Mandatory=$true)]
    [string]$GoalTitle,

    [string]$Objective = "",

    [string]$Trigger = "manual",

    [switch]$SkipSignal
)

$ErrorActionPreference = "Continue"
$repoRoot = Get-Location

# Create run
$runId = "run-" + (Get-Date -Format "yyyyMMdd-HHmmss")
$runDir = Join-Path ".agent/runs" $runId
New-Item -ItemType Directory -Path $runDir -Force | Out-Null

# Run manifest
$manifest = @{
    run_id = $runId
    created_at = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss")
    repo = (Split-Path -Leaf $repoRoot)
    objective = $Objective
    trigger = $Trigger
    actor = "director"
    command = "run-goal"
    run_dir = $runDir
    safety_mode = "strict"
}
$manifest | ConvertTo-Json -Depth 3 | Set-Content -Path (Join-Path $runDir "run-manifest.json")

# Status
$status = @{
    run_id = $runId
    repo = (Split-Path -Leaf $repoRoot)
    phase = "goal"
    status = "running"
    agents = @()
    files_changed = @()
    commands_run = @("run-goal.ps1")
    verification = @{ passed = 0; failed = 0; skipped = 0; details = @() }
    review_verdict = "pending"
    signal_notifications = @()
    deepseek_verification = @{ verdict = "not_run"; ran = $false }
    next_action = "Run scout to explore codebase"
}
$status | ConvertTo-Json -Depth 3 | Set-Content -Path (Join-Path $runDir "status.json")

# Goal file
$dt = Get-Date -Format "yyyy-MM-ddTHH:mm:ss"
$goalLines = @()
$goalLines += "# Goal: $GoalTitle"
$goalLines += ""
$goalLines += "**Run ID:** $runId"
$goalLines += "**Created:** $dt"
$goalLines += "**Trigger:** $Trigger"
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

# Update state
$stateFile = ".agent/state.json"
if (Test-Path $stateFile) {
    $state = Get-Content $stateFile -Raw | ConvertFrom-Json
    $state.last_run_id = $runId
    $state.status = "running"
    $state.objective = $Objective
    $state.current_phase = "goal"
    $state.review_required = $false
    $state.blockers = @()
    $state.updated_at = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss")
    $state | ConvertTo-Json -Depth 3 | Set-Content -Path $stateFile
}

# Signal ping
if (-not $SkipSignal) {
    $signalScript = Join-Path "scripts/agent" "signal-notify.ps1"
    if (Test-Path $signalScript) {
        & $signalScript -Milestone "Goal started: $GoalTitle" -RunId $runId -Phase "goal" -Status "running" -NextAction "scout" 2>$null
    }
}

# Write event
$eventScript = Join-Path "scripts/agent" "write-run-event.ps1"
if (Test-Path $eventScript) {
    & $eventScript -RunDir $runDir -Type "goal" -Message "Goal created: $GoalTitle"
}

Write-Output "=== Goal Created ==="
Write-Output "Run ID: $runId"
Write-Output "Run Dir: $runDir"
Write-Output ""
Write-Output "Next: Use 'scout' to explore the codebase, or open '$runDir/00-goal.md' to refine the goal."
