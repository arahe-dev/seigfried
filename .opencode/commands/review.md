# /review — Review Patch

Reviews the current diff for correctness, security, and compatibility.

**Agent:** reviewer

**Workflow:**
1. Reviewer inspects git diff
2. Checks correctness, regressions, security, Windows compatibility
3. Outputs verdict

**Usage:**
```
> review
```

**Output:**
- `REVIEW_VERDICT: pass | pass_with_notes | blocked`
- Findings and notes
