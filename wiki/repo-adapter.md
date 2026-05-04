# Repo Adapter

## Current Detection

**Type:** unknown/general  
**Confidence:** high  
**Repo:** seigfried  

## Evidence

- No `package.json` found — not a Node/frontend project
- No `Cargo.toml` found — not a Rust workspace
- No `pyproject.toml` found — not a Python project
- No `.git` directory — repository not initialized
- Directory contains only the agent framework scaffold

## Detected Commands

**Safe:**
- `Get-ChildItem -Recurse` (structural checks)
- `scripts/agent/check-json.ps1`
- `scripts/agent/check-powershell.ps1`

**Dangerous:** None (no existing codebase to damage)

## How Repo Detection Works

The `detect-repo.ps1` script inspects the repository for known project markers:

### paper-recall
- `package.json` with React, Vite, TypeScript, or Excalidraw dependencies
- Source files with board/export/transcript parser terms
- Commands: `npm run lint`, `npm run build`

### piqwen-experimental
- PowerShell scripts referencing piqwen, llama.cpp, Qwen, GBNF, ngram
- Smoke test scripts
- Local model configs

### ivy
- llama.cpp, Qwen, hot-session, tool-call reliability terms
- Python benchmark/eval scripts
- SQLite/FTS5 references

### signal
- Cargo workspace with signal-related crates
- Axum/Tokio/rusqlite dependencies
- Web Push / Tailscale references
- Commands: `cargo fmt --check`, `cargo check`, `cargo test`

### unknown/general
- No strong match to known types
- Generic verification commands only

## Risks (This Repo)

None — this is a clean scaffold workspace.

## Suggested First Tasks

1. Initialize git: `git init`
2. Copy this scaffold to one of your active projects
3. Run `detect-repo.ps1` in the target repo
4. Run `verify` to check the target project's health

## Customizing the Adapter

To add detection for a new project type, edit:
- `scripts/agent/detect-repo.ps1` — detection logic
- `.opencode/agents/repo-adapter.md` — agent prompt
- This wiki page — documentation
