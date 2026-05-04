# FAQ

## Why isn't this a custom agent runtime?

Building a custom runtime would add enormous complexity and dependencies. This framework layers on top of your existing harness (OpenCode/Codex), adding structure, safety, and artifacts without replacing the underlying agent engine.

## Why is review mandatory?

The review gate prevents unchecked changes from being marked complete. It's the minimum viable safety layer — patchers can make mistakes, and a second set of eyes (agent or human) catches them before they're finalized.

## Why is Signal best-effort?

Signal requires a running daemon that may not always be available. Making it a hard dependency would make the framework fragile. Best-effort means: if it works, great; if not, nothing breaks.

## Why is DeepSeek optional?

DeepSeek V4 Flash is an external verification service requiring an API key and network access. It's a nice-to-have quality check, not a core dependency. The framework functions fully without it.

## How do I copy this scaffold to another repo?

```powershell
# Copy the framework files
Copy-Item -Path AGENTS.md,opencode.jsonc -Destination ..\other-repo\
Copy-Item -Path .opencode,.agent,scripts,wiki -Destination ..\other-repo\ -Recurse

# Re-detect the target repo
cd ..\other-repo
.\scripts\agent\detect-repo.ps1 -VerboseOutput

# Run verification
.\scripts\agent\run-verify.ps1
```

## Can I delete the framework?

Yes. Delete these directories:
- `.agent/`
- `.opencode/`
- `scripts/agent/`
- `wiki/`
- `AGENTS.md`
- `opencode.jsonc`

The framework leaves no hooks, daemons, or persistent processes. It's just files.

## How do I add a new agent?

1. Create the agent prompt in `.opencode/agents/<name>.md`
2. Add the agent definition to `opencode.jsonc`
3. Create a command definition in `.opencode/commands/<name>.md` (if needed)
4. Add the agent to `wiki/agents.md`

## How do I add a new project type detection?

1. Add detection logic to `scripts/agent/detect-repo.ps1`
2. Update `.opencode/agents/repo-adapter.md` with detection rules
3. Update `wiki/repo-adapter.md` with documentation

## Can I use this with Claude Code or other harnesses?

`AGENTS.md` is designed to be portable. It uses standard conventions (AGENT_RUN_SUMMARY, review gate, artifact management) that any LLM coding tool can follow. The PowerShell scripts work independently of any harness.

## Do I need to set up model routing?

No. Model routing is documented as a future design intent. The framework works with whatever model your harness provides. You can assign different models later by editing `opencode.jsonc`.

## Can I run multiple goals at once?

The framework tracks one goal at a time in `.agent/state.json`. Multiple runs are stored in `.agent/runs/` but only the latest is "active". For parallel work, you can create runs manually, but the state file tracks one active goal.

## Is this production-ready?

For a lightweight scaffold: yes. It provides structure, safety, and audit trails without heavy dependencies. The production-readiness checklist helps you verify specific changes before shipping them.

## Can I contribute improvements?

This is a local scaffold — modify it freely. If you improve the detection logic, scripts, or agent prompts, update the wiki to match.
