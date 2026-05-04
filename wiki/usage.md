# Usage Guide

## Command Reference

### Goal Management

**Start a new goal**
```
> run goal "Add dark mode toggle to settings"
```
Creates a new run directory, records the goal, pings Signal (if available).

**Check current status**
```
> status
```
Shows the current goal, phase, review status, and next action.

### Exploration & Planning

**Explore the codebase (read-only)**
```
> scout "Find all API endpoint handlers"
```
Searches for relevant files, produces an evidence ledger with file:line citations.

**Create a patch plan**
```
> plan
```
Turns scout findings into a bounded patch plan with exact files and changes.

### Implementation & Review

**Implement the patch**
```
> patch
```
Implements changes per the plan. Sets `needs_review = true`.

**Review the changes**
```
> review
```
Reviews diff for correctness, security, and compatibility. Outputs verdict.

### Verification

**Run verification commands**
```
> verify
```
Runs safe lint/build/test commands. Options: `-NoMutate`, `-SkipLong`.

**Production readiness check**
```
> ship-check
```
Runs the full production-readiness checklist. Outputs ship/no-ship verdict.

### Notifications

**Send a Signal milestone ping**
```
> signal-notify "Deploy complete"
```
Best-effort. Nonblocking. Logged to `.agent/reports/signal-notification-log.md`.

**Run DeepSeek verification**
```
> deepseek-verify
```
Sends scaffold to DeepSeek V4 Flash for external verification. Requires `$env:DEEPSEEK_API_KEY`.

## Using PowerShell Scripts Directly

All commands can be run as standalone PowerShell scripts:

```powershell
# Create a new run
.\scripts\agent\new-run.ps1 -GoalTitle "My Goal" -Objective "Do something useful"

# Detect repo type
.\scripts\agent\detect-repo.ps1 -VerboseOutput

# Run verification
.\scripts\agent\run-verify.ps1

# Check status
.\scripts\agent\run-status.ps1

# Send Signal ping
.\scripts\agent\signal-notify.ps1 -Milestone "Test ping"

# Run DeepSeek verification
.\scripts\agent\deepseek-verify.ps1
```

## Run Artifacts

Every run produces:

```
.agent/runs/<run-id>/
  00-goal.md          — What we're trying to do
  01-plan.md          — How we'll do it
  02-actions.md       — What was done
  03-verification.md  — Test/lint/build results
  04-review.md        — Review verdict
  05-final.md         — Completion summary
  events.jsonl        — Time-ordered event log
  commands.log        — Commands executed
  diff.patch          — Git diff of changes
  status.json         — Current run status
  run-manifest.json   — Run metadata
```
