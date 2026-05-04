# Workflows

## Persistent Goal Mode

The framework keeps your goal alive across sessions:

1. **Start:** `> run goal "..."` creates a run directory with all artifacts
2. **Progress:** Each subagent writes their output to the run directory
3. **State:** `.agent/state.json` tracks the current goal and phase
4. **Resume:** OpenCode/Codex reads AGENTS.md and can resume where you left off

```
User goal
  -> director plans
  -> scout inspects
  -> planner scopes
  -> patcher edits
  -> test-runner verifies
  -> reviewer reviews
  -> security-auditor checks (when needed)
  -> docs-writer updates wiki/status
  -> Signal notifies
  -> optional DeepSeek V4 Flash verifies
  -> run artifacts saved
```

## Auto-Review Mode

Code changes always go through the review gate:

1. Patcher implements changes
2. Patcher sets `needs_review = true`
3. Patcher CANNOT mark task complete
4. Reviewer inspects diff
5. Reviewer outputs: `REVIEW_VERDICT: pass | pass_with_notes | blocked`
6. If blocked: director stops and states the blocker
7. If pass: director completes the task

## Repo Detection Workflow

1. Framework startup or `detect-repo.ps1` runs
2. Checks for `package.json`, `Cargo.toml`, `pyproject.toml`
3. Searches source files for project-specific terms
4. Assigns type and confidence
5. Saves `.agent/reports/repo-detection.md` and `.agent/config.json`
6. Safe verification commands are discovered from the detected project type

## Verification Workflow

1. Test-runner reads `.agent/config.json` for safe commands
2. Runs JSON validation (`check-json.ps1`)
3. Runs PowerShell syntax check (`check-powershell.ps1`)
4. Runs repo-specific commands (npm lint/build, cargo check, etc.)
5. Saves output to `.agent/reports/latest-verification.md` and run directory
6. Reports pass/fail/skipped counts

## Signal Milestone Ping Workflow

1. `signal-notify.ps1` is called at a milestone
2. Looks for Signal CLI executable in standard locations
3. If found: sends nonblocking ping via `send` or `ask`
4. If not found: logs skipped, exits 0
5. All attempts logged to `.agent/reports/signal-notification-log.md`
6. No tokens printed or stored

## DeepSeek Verification Workflow

1. `deepseek-verify.ps1` is called
2. Checks for `$env:DEEPSEEK_API_KEY` — skips if missing
3. Collects scaffold artifacts (AGENTS.md, opencode.jsonc, agent prompts, etc.)
4. Sends to DeepSeek Chat Completions API
5. Parses JSON response
6. Saves `.agent/reports/deepseek-v4-flash-verification.json` and `.md`
7. Exits 0 unless `-Strict` is passed and issues found

## Human Intervention Workflow

The framework stops and asks the user when:

- A dependency must be added
- More than 5 files need code changes
- Auth/security/network behavior changes
- A destructive command is needed
- A long benchmark is required
- Tests fail twice for different reasons
- Model/tool output becomes malformed
- Review verdict is blocked
- Unclear repo state could cause data loss
