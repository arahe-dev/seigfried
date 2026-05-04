# AGENTS.md — Project Agent Framework

## Project Purpose

This is a lightweight multi-agent development framework scaffold. It provides a controlled development loop using OpenCode/Codex-style harness agents.

- Repo type: unknown/general (clean scaffold workspace)
- Platform: Windows + PowerShell
- Harness: OpenCode Go (primary), Codex-compatible (portable)

## Operating Rules

### All Agents Must:
1. Write an AGENT_RUN_SUMMARY block at the end of every response
2. Update `.agent/runs/<run_id>/` with artifacts for every task
3. Never edit `.agent/runs/` or `.agent/reports/` of other runs
4. Follow the review gate: patcher cannot mark complete without reviewer
5. Stop on blockers and state the blocker clearly

### Scope
- Prefer fewest files changed
- No broad refactors unless explicitly requested
- No new dependencies without explicit justification
- No removing user files
- No public network exposure

### Verification
Before marking work complete:
- Run all safe verification commands
- Update run artifacts
- Run through review gate if code was changed
- Log results in the run directory

## Safety Rules

### NEVER:
- git push
- git reset --hard or force-push
- Delete user files
- Expose local services publicly
- Print or store API keys / tokens / secrets
- Add dependencies without user approval
- Run destructive commands without user approval
- Auto-format the entire repo

### ASK Before:
- Installing packages (npm install, cargo add, pip install)
- Changing auth/security/network behavior
- Modifying more than 5 files
- Running long benchmarks or model inference
- Making irreversible data changes

## Verification Commands

Discovered per-project from package.json / Cargo.toml / scripts. Run the repo adapter first.

Typical safe commands:
- `npm run lint` / `npm run build`
- `cargo fmt --check` / `cargo check` / `cargo test`
- `python -m pytest` (if fast and safe)
- `scripts/agent/check-json.ps1`
- `scripts/agent/check-powershell.ps1`

## Review Gate

1. Patcher sets `needs_review = true`
2. Reviewer inspects diff and outputs:
   ```
   REVIEW_VERDICT: pass | pass_with_notes | blocked
   ```
3. If blocked: Director must stop, state blocker, and wait for guidance
4. If pass or pass_with_notes: Workflow continues

## Signal Notifications

Best-effort milestone pings to local Signal daemon.
- Script: `scripts/agent/signal-notify.ps1`
- Nonblocking by default
- Logs to `.agent/reports/signal-notification-log.md`
- See: wiki/signal-notifications.md

## DeepSeek V4 Flash Verification

Optional external scaffold/review verification.
- Script: `scripts/agent/deepseek-verify.ps1`
- Requires `$env:DEEPSEEK_API_KEY`
- Nonblocking by default
- See: wiki/deepseek-verification.md

## Run Artifacts

Every run stores artifacts in `.agent/runs/<run_id>/`:
- `00-goal.md`, `01-plan.md`, `02-actions.md`, `03-verification.md`, `04-review.md`, `05-final.md`
- `events.jsonl`, `commands.log`, `diff.patch`, `status.json`, `run-manifest.json`

## Model Routing (Future)

- Strong model: director, patcher, reviewer, security-auditor
- Cheap model: scout, docs-writer, status
- Local Qwen (future): read-only summaries, log parsing
- DeepSeek V4 Flash: external scaffold verification

## Quick Reference

```
> run goal          — Start a new goal
> scout             — Explore codebase (read-only)
> plan              — Create patch plan
> patch             — Implement changes
> review            — Review diff
> verify            — Run verification
> status            — Check current state
> ship-check        — Production readiness
> signal-notify     — Send milestone ping
> deepseek-verify   — External verification
```

Detailed agent behavior: `.opencode/agents/`
Workflow details: `wiki/`
