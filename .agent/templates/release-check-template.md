# Production Readiness Checklist

**Date:** {TIMESTAMP}
**Release:** {VERSION}
**Reviewer:** {REVIEWER}

## Checklist

### Core Quality
- [ ] All tests pass
- [ ] Lint passes (no new warnings)
- [ ] Build succeeds (release mode where applicable)
- [ ] No compiler warnings introduced

### Documentation
- [ ] Wiki updated
- [ ] AGENTS.md reflects current state
- [ ] Breaking changes documented

### Security
- [ ] No secrets committed (tokens, keys, passwords)
- [ ] No public network exposure
- [ ] Default configs are safe
- [ ] Auth/pairing reviewed if changed

### Network Exposure
- [ ] Daemons bound to 127.0.0.1 by default
- [ ] No public Tailscale Funnel unless explicit
- [ ] VAPID keys not in repo

### Windows Compatibility
- [ ] Works on Windows PowerShell
- [ ] Paths use correct separators
- [ ] No Unix-only assumptions

### Rollback
- [ ] Rollback notes documented
- [ ] No irreversible data migrations without backup

### User-Visible Behavior
- [ ] Changes listed in release notes
- [ ] No unexpected behavior changes

### Packaging/Release Risk
- [ ] No broken exports or API surfaces
- [ ] Dependencies are pinned where needed

## Verdict

**SHIP_CHECK:** {ready | not_ready | needs_review}

## Notes

{NOTES}
