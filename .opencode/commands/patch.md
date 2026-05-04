# /patch — Implement Changes

Implements the patch plan. Fewest files possible.

**Agent:** patcher

**Workflow:**
1. Patcher reads the patch plan
2. Implements changes in specified files
3. Preserves code conventions
4. Saves diff to run artifacts
5. Sets `needs_review = true`

**Usage:**
```
> patch
```

**Output:**
- Files changed
- Diff summary
- Review flag set
