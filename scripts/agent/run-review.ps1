# run-review.ps1 — Review current changes
param(
    [string]$RunDir = "",
    [switch]$Strict
)

$ErrorActionPreference = "Continue"

if ($RunDir -eq "") {
    $latest = Get-ChildItem -Path ".agent/runs" -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
    if ($latest) { $RunDir = $latest.FullName }
}

if (-not (Test-Path $RunDir)) {
    $RunDir = ".agent/runs/review-manual"
    New-Item -ItemType Directory -Path $RunDir -Force | Out-Null
}

$reportDir = ".agent/reports"
if (-not (Test-Path $reportDir)) {
    New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
}

Write-Output "=== Review ==="
Write-Output "Run: $RunDir"
Write-Output ""

# Get git diff
$diff = git diff --stat 2>&1
$diffFull = git diff 2>&1

Write-Output "--- Diff Stat ---"
Write-Output $diff
Write-Output ""

# Check for secrets (basic scan — never print matches)
$secretsPattern = 'API_KEY|SECRET|TOKEN|PASSWORD|VAPID|PRIVATE.?KEY|sk-[a-zA-Z0-9]{20,}'
$secretHits = git diff 2>&1 | Select-String -Pattern $secretsPattern -ErrorAction SilentlyContinue
$secretCount = 0
if ($secretHits) { $secretCount = $secretHits.Count }

# Generate review report
$reviewReport = @"
# Review Report

**Run ID:** $(Split-Path -Leaf $RunDir)
**Date:** $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
**Reviewer:** automated (manual review recommended)

## Diff Summary

```
$diff
```

## Diff Details

<details>
<summary>Full Diff</summary>

```diff
$diffFull
```

</details>

## Review Checklist

- [ ] **Correctness**: Does the change achieve the stated goal?
- [ ] **Regressions**: Any unintended behavior changes?
- [ ] **Security**: No secrets, auth bypasses, or public exposure
- [ ] **Windows Compatibility**: Works on Windows
- [ ] **Local-First**: No unintended network exposure
- [ ] **Tests**: Adequate test coverage
- [ ] **Dependencies**: No unnecessary new dependencies
- [ ] **Code Style**: Follows project conventions

## Automated Checks

- Files changed: $($diff.Count) (stat lines)
- Secret scan: $secretCount potential hits (MANUAL REVIEW REQUIRED)
  $(if ($secretCount -gt 0) { "  WARNING: Potential secrets in diff — do NOT commit!" })

## Verdict

**REVIEW_VERDICT:** pending_manual_review

> This was an automated pre-review. A full review by the reviewer agent or human is required.
> Run 'review' in the harness for a full agent review.

## Notes

- Review gate: `needs_review` should be true before marking complete
- If blocked, the director must stop and state the blocker
"@

if ($secretCount -gt 0) {
    $reviewReport += @"

**BLOCKER WARNING:** Potential secrets detected in diff. Do NOT proceed until manually verified.
"@
}

$reviewReportPath = Join-Path $reportDir "latest-review.md"
$reviewReport | Set-Content -Path $reviewReportPath

# Also save to run directory
$reviewRunPath = Join-Path $RunDir "04-review.md"
$reviewReport | Set-Content -Path $reviewRunPath

Write-Output "Review report saved to: $reviewReportPath"
Write-Output "Review report saved to: $reviewRunPath"

if ($secretCount -gt 0 -and $Strict) {
    Write-Output ""
    Write-Output "STRICT MODE: Potential secrets detected. Marking as blocked."
    exit 1
}

exit 0
