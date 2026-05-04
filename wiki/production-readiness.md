# Production Readiness

## Checklist

Before releasing or marking a significant change complete, verify:

### Core Quality
- [ ] All tests pass
- [ ] Lint passes (no new warnings)
- [ ] Build succeeds (release mode where applicable)
- [ ] No compiler warnings introduced

### Documentation
- [ ] Wiki updated for user-visible changes
- [ ] AGENTS.md reflects current repo state
- [ ] Breaking changes documented with migration path

### Security
- [ ] No secrets committed (API keys, tokens, passwords, VAPID keys)
- [ ] No public network exposure (bind to 127.0.0.1 by default)
- [ ] Default configs are safe (no open ports, no admin by default)
- [ ] Auth/pairing reviewed if changed

### Network Exposure
- [ ] Daemons bound to 127.0.0.1 (not 0.0.0.0)
- [ ] No Tailscale Funnel in default config
- [ ] No public hosting or tunnel commands in defaults

### Windows Compatibility
- [ ] Works on Windows PowerShell 5.1+
- [ ] Paths use correct separators (backslash or forward-slash compatible)
- [ ] No Unix-only assumptions (no `&&` chaining, no `||`, no `#!/bin/bash`)
- [ ] Scripts use `param()` blocks

### Rollback
- [ ] Rollback notes documented in the run artifacts
- [ ] No irreversible data migrations without backup plan
- [ ] Previous version can be restored

### User-Visible Behavior
- [ ] All behavior changes listed in release notes
- [ ] No unexpected side effects on existing features
- [ ] UI/CLI changes documented in wiki

### Packaging/Release Risk
- [ ] No broken exports or API surfaces
- [ ] Dependencies are pinned where needed
- [ ] Build artifacts are clean (no leftover test files)

## Running the Check

```
# From harness
> ship-check

# Direct PowerShell
.\scripts\agent\run-ship-check.ps1
```

Output saved to: `.agent/reports/latest-ship-check.md`

## Verdict

- **ready:** All checks pass, change is safe to ship
- **not_ready:** Blocking issues exist that must be resolved
- **needs_review:** Some checks need human judgment (auth changes, network exposure review)
