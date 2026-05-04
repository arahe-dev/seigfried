# /status — Check Current State

Shows the current goal, run status, and next action.

**Agent:** none (uses tools directly or docs-writer)

**Workflow:**
1. Reads `.agent/state.json`
2. Reads latest run status
3. Summarizes current state

**Usage:**
```
> status
```

**Output:**
- Current goal
- Current phase
- Review status
- Next action
