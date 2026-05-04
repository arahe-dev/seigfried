# Agents

## What Agents Are

Agents are specialized AI assistants that each play a specific role in the development workflow. They coordinate through the framework rather than interacting directly.

## Agent Directory

### Director
- **Role:** Primary orchestrator
- **Can edit code?** No
- **Permissions:** Read-only, updates state and run artifacts
- **Use when:** Starting a new goal, coordinating subagents, resolving blocked states
- **Output:** `AGENT_RUN_SUMMARY` with objective, workflow, next action, stop conditions

### Scout
- **Role:** Read-only codebase explorer
- **Can edit code?** No
- **Permissions:** Read all files, run safe search commands
- **Use when:** Need to find relevant code, understand codebase structure
- **Output:** `AGENT_RUN_SUMMARY` with evidence ledger, risks, recommendations

### Planner
- **Role:** Patch plan creator
- **Can edit code?** No
- **Permissions:** Read all files, no writes
- **Use when:** Scout has provided evidence, need a bounded implementation plan
- **Output:** `PATCH PLAN` with files, changes, acceptance criteria, rollback notes

### Patcher
- **Role:** Code implementer
- **Can edit code?** Yes (bounded scope)
- **Permissions:** Edit specified files, run git diff
- **Use when:** Plan is ready, need to implement changes
- **Output:** `PATCH SUMMARY` with files changed, diff stat, review flag
- **Important:** Cannot mark task complete. Sets `needs_review = true`.

### Reviewer
- **Role:** Diff reviewer
- **Can edit code?** No
- **Permissions:** Read all files, run git diff/log
- **Use when:** Patcher has completed changes
- **Output:** `REVIEW_VERDICT: pass | pass_with_notes | blocked`

### Test Runner
- **Role:** Verification executor
- **Can edit code?** No
- **Permissions:** Run safe commands (lint, build, test)
- **Use when:** Need to verify changes pass all checks
- **Output:** `VERIFICATION REPORT` with pass/fail/skip counts

### Docs Writer
- **Role:** Documentation updater
- **Can edit code?** Yes (wiki/docs only)
- **Permissions:** Write to wiki/ and .agent/reports/
- **Use when:** Need to update docs after changes
- **Output:** Updated wiki pages or reports

### Security Auditor
- **Role:** Security reviewer
- **Can edit code?** No
- **Permissions:** Read all files, run safe search commands
- **Use when:** Auth, secrets, or network exposure is involved
- **Output:** `SECURITY AUDIT REPORT` with findings and verdict
- **Important:** Never prints secret values. Reports count and file paths only.

### Benchmark Analyst
- **Role:** Benchmark/log summarizer
- **Can edit code?** No
- **Permissions:** Read benchmark artifacts and logs
- **Use when:** Have benchmark results to analyze (Ivy/PiQwen projects)
- **Output:** `BENCHMARK ANALYSIS` with exact artifact paths cited
- **Important:** Never invents performance claims.

### Release Manager
- **Role:** Production readiness checker
- **Can edit code?** No
- **Permissions:** Run safe commands, read reports
- **Use when:** Preparing for release or checking production readiness
- **Output:** `SHIP CHECK REPORT` with ship/no-ship verdict

### Repo Adapter
- **Role:** Repo type detector
- **Can edit code?** No
- **Permissions:** Read all files, write config/reports
- **Use when:** First run in a repo, after major restructure
- **Output:** `REPO DETECTION` with type, confidence, safe commands

## Model Routing (Future)

- **Strong models:** director, patcher, reviewer, security-auditor
- **Cheap models:** scout, docs-writer, status
- **Local Qwen (future):** read-only summaries, log parsing
- **DeepSeek V4 Flash:** external scaffold verification

This routing is documented as a design intent but not required today.
