# /ship-check — Production Readiness

Runs the full production-readiness checklist.

**Agent:** release-manager

**Workflow:**
1. Runs checklist from `.agent/templates/release-check-template.md`
2. Checks tests, lint, build, security, docs
3. Produces ship/no-ship recommendation

**Usage:**
```
> ship-check
```

**Output:**
- Checklist results
- `SHIP_CHECK: ready | not_ready | needs_review`
