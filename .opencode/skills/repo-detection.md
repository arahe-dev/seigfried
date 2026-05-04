# Repo Detection

## Purpose
Detect the current repository type and apply project-specific safety and verification rules.

## When to Use
- First run in a new or copied workspace
- After major project restructure
- When verification commands are unknown

## Detection Categories

### paper-recall
- package.json with React, Vite, TypeScript, Excalidraw
- Board/export/scene JSON terms in source
- CLI: `npm run lint`, `npm run build`

### piqwen-experimental
- PowerShell scripts referencing piqwen/llama.cpp/Qwen
- GBNF/ngram/high-context experiment scripts
- Smoke test scripts
- CLI: smoke tests, local server checks

### ivy
- llama.cpp/Qwen/hot-session references
- Python benchmark/eval scripts
- SQLite/FTS5 references
- Structured run artifacts
- CLI: `python -m pytest`, benchmark scripts

### signal
- Cargo workspace with signal-related crates
- Axum/Tokio/rusqlite dependencies
- Web Push / Tailscale references
- CLI: `cargo fmt --check`, `cargo check`, `cargo test`

### unknown/general
- No strong match to known project types
- CLI: generic (Get-ChildItem, basic checks)

## Process
1. Check for key marker files (package.json, Cargo.toml, pyproject.toml)
2. Check for project-specific terms in those files
3. Assign confidence level
4. Write `.agent/reports/repo-detection.md`
5. Update `.agent/config.json`
