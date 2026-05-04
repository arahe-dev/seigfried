# run-patch.ps1 — Implement a patch plan
param(
    [string]$RunDir = ""
)

$ErrorActionPreference = "Continue"

if ($RunDir -eq "") {
    $latest = Get-ChildItem -Path ".agent/runs" -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
    if ($latest) { $RunDir = $latest.FullName }
}

if (-not (Test-Path $RunDir)) {
    Write-Error "Run directory not found: $RunDir"
    exit 1
}

$planFile = Join-Path $RunDir "01-plan.md"
if (-not (Test-Path $planFile)) {
    Write-Output "No plan file found at $planFile"
    Write-Output "Run 'plan' first to create a patch plan."
    exit 1
}

Write-Output "=== Patch Instructions ==="
Write-Output "Run: $RunDir"
Write-Output ""
Write-Output "Read the plan: $planFile"
Write-Output ""
Write-Output "Then:"
Write-Output "1. Read target files thoroughly before editing"
Write-Output "2. Implement changes per the plan"
Write-Output "3. Run 'git diff --stat' to summarize"
Write-Output "4. Save full diff to: $RunDir/diff.patch"
Write-Output "5. Set needs_review = true"
Write-Output "6. DO NOT mark task complete (reviewer must verify)"

# Save pre-patch git status
$statusBefore = git status --short 2>&1
$statusFile = Join-Path $RunDir "02-actions.md"
@"
# Actions — $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")

## Pre-Patch Git Status
```
$statusBefore
```

## Patch Instructions
See plan: `01-plan.md`
Patcher must implement changes, save diff, and set needs_review = true.

"@ | Set-Content -Path $statusFile

Write-Output ""
Write-Output "Pre-patch status saved to: $statusFile"
