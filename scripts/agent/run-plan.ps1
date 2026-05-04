# run-plan.ps1 — Create a patch plan from goal and scout findings
param(
    [string]$RunDir = "",
    [string]$GoalFile = ""
)

$ErrorActionPreference = "Continue"

if ($RunDir -eq "") {
    $latest = Get-ChildItem -Path ".agent/runs" -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
    if ($latest) { $RunDir = $latest.FullName }
}

if (-not (Test-Path $RunDir)) {
    Write-Error "Run directory not found: $RunDir"
    Write-Output "Use 'run-goal.ps1' first or specify -RunDir"
    exit 1
}

if ($GoalFile -eq "") {
    $GoalFile = Join-Path $RunDir "00-goal.md"
}

$goalContent = if (Test-Path $GoalFile) { Get-Content $GoalFile -Raw } else { "No goal file found" }

Write-Output "=== Patch Plan ==="
Write-Output "Run: $RunDir"
Write-Output ""

Write-Output "The planner must review the following and create a bounded patch plan:"
Write-Output ""
Write-Output "--- Goal ---"
Write-Output $goalContent
Write-Output ""

Write-Output "=== Planning Instructions ==="
Write-Output ""
Write-Output "1. Define EXACT files to modify (prefer 1-3 files)"
Write-Output "2. Define EXACT changes per file"
Write-Output "3. Set acceptance criteria"
Write-Output "4. Include rollback notes"
Write-Output "5. No unrelated refactors"
Write-Output "6. No new dependencies without justification"
Write-Output ""
Write-Output "Save plan to: $RunDir/01-plan.md"
