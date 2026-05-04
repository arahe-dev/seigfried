# Project Agent Framework

## What This Is

A lightweight multi-agent development framework that turns vague goals into a controlled development loop. It uses your existing coding harness (OpenCode/Codex) and adds structure, safety, and audit trails.

## What This Is NOT

- A custom chat UI
- A custom LLM inference engine
- A platform with many dependencies
- A hosted service
- A CI/CD system

## Quick Start

1. **Start a goal**
   ```
   > run goal "Your goal here"
   ```

2. **Explore the codebase**
   ```
   > scout "Find relevant code"
   ```

3. **Plan the change**
   ```
   > plan
   ```

4. **Implement the change**
   ```
   > patch
   ```

5. **Verify the change**
   ```
   > verify
   ```

6. **Review and complete**
   ```
   > review
   ```

## Current Repo

**Detected type:** unknown/general (clean scaffold workspace)

This is a fresh workspace. Copy this scaffold to one of your active projects:
- `paper-recall` — Vite + React + TypeScript + Excalidraw
- `piqwen-experimental` — PowerShell + llama.cpp + local Qwen
- `ivy` — Python + llama.cpp + benchmark lab
- `signal` — Rust + Axum/Tokio + local push protocol

## Where Things Are

| What | Where |
|------|-------|
| Agent prompts | `.opencode/agents/` |
| Command definitions | `.opencode/commands/` |
| Skills/workflows | `.opencode/skills/` |
| Run artifacts | `.agent/runs/<run-id>/` |
| Reports | `.agent/reports/` |
| Scripts | `scripts/agent/` |
| Wiki (you're here) | `wiki/` |
| Framework config | `opencode.jsonc` |
| Portable agent instructions | `AGENTS.md` |

## Recommended First Run

```
> scout "List all files and detect repo type"
> verify
> status
```

This will explore the workspace, run verification, and show you the current state.
