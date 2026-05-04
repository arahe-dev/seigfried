# Repo Detection Report

**Generated:** 2026-05-05  
**Run ID:** run-20260505-012855

## Detected Type

**unknown/general** (confidence: high)

## Evidence

- No `package.json` found → not Node/frontend project
- No `Cargo.toml` found → not Rust workspace
- No `pyproject.toml` found → not Python project
- No `*.ps1` scripts found → not PowerShell project
- No `.git` directory → not a git repository (uninitialized)
- Directory is empty except for agent framework scaffold

## Detected Commands

None. This is a clean workspace with no project-specific commands.

## Recommended Verification Commands

- `Get-ChildItem -Recurse` — structural checks only
- JSON validation via `check-json.ps1`
- PowerShell syntax via `check-powershell.ps1`

## Dangerous Commands to Avoid

- N/A — no existing codebase to damage

## Recommended First Goal

Initialize a git repository and copy this scaffold to one of your active projects:
- `paper-recall` (Vite + React + TypeScript + Excalidraw)
- `piqwen-experimental` (PowerShell + llama.cpp + local Qwen)
- `ivy` (Python + llama.cpp + benchmark lab)
- `signal` (Rust + Axum/Tokio + local push protocol)

Or begin a new project using this framework.

## Adapter Notes

This scaffold is designed to be portable. When copied to a target repo:
1. Run `scripts/agent/detect-repo.ps1` to auto-detect the target project type
2. The repo-adapter agent will update `.agent/config.json` with project-specific rules
3. Safe verification commands will be discovered from package.json / Cargo.toml / scripts
