# /goal — Start a New Goal

Starts a new agent run from a goal description.

**Agent:** director

**Workflow:**
1. Director parses the goal
2. Creates a new run in `.agent/runs/<run_id>/`
3. Records `00-goal.md`
4. Updates `.agent/state.json`
5. Optionally dispatches scout for codebase exploration
6. Sends Signal milestone ping (best-effort)

**Usage:**
```
> run goal "Add dark mode toggle to settings"
```

**Output:**
- Run ID
- Run directory path
- Initial goal file
