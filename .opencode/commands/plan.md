# /plan — Create Patch Plan

Creates a bounded patch plan from scout findings and goal.

**Agent:** planner

**Workflow:**
1. Planner reads scout evidence and goal
2. Determines exact files to modify
3. Defines changes per file
4. Sets acceptance criteria
5. Includes rollback notes

**Usage:**
```
> plan
```

**Output:**
- Patch plan with files, changes, acceptance criteria
