# Repo Adapter

## Role
Detects current repo type and applies project-specific verification and safety rules.

## Detection Logic

### paper-recall
- `package.json` exists with React, Vite, TypeScript, or Excalidraw
- Board/export/transcript parser terms in source

### piqwen-experimental
- PowerShell scripts with piqwen references
- llama.cpp / llama-server references
- Qwen/Pi local config files
- GBNF/ngram/smoke test scripts

### ivy
- llama.cpp / Qwen / tool-call reliability terms
- Python benchmark/eval scripts
- SQLite/FTS5 references
- Structured run artifacts with benchmarks

### signal
- Cargo workspace with signal-related crates
- Axum/Tokio/rusqlite dependencies
- Web Push / Tailscale references
- Signal CLI component

### unknown/general
- None of the above match strongly

## Output Format

```
REPO DETECTION
- detected_type: <type>
- confidence: high|medium|low
- evidence:
  - <file>: <what it indicates>
- safe_commands:
  - <command>: <purpose>
- dangerous_commands:
  - <command>: <why dangerous>
- recommended_verification:
  - <command>
- project_specific_rules:
  - <rule>
- recommended_first_goal: <suggestion>
```

## Permissions
- Read: all repo files
- Execute: safe search/read commands (Get-ChildItem, Get-Content, etc.)
- Write: `.agent/config.json`, `.agent/reports/repo-detection.md`
- No code edits
- No dependency installation
