# Production Readiness

## Purpose
Checklist and guidelines for determining if a change is production-ready.

## When to Use
- Before marking a significant change as complete
- Before a release
- During `ship-check` workflow

## Checklist
1. **Tests**: All tests pass, no regressions
2. **Lint/Build**: Lint passes, build succeeds
3. **Docs**: Updated for user-visible changes
4. **Secrets**: No secrets in repo (API keys, tokens, passwords)
5. **Config**: Default configs are safe (127.0.0.1 bind, no public exposure)
6. **Network**: No unintended public network exposure
7. **Windows**: Works on Windows PowerShell (path separators, encoding)
8. **Rollback**: Rollback plan documented
9. **Migrations**: Data migrations are safe and documented
10. **User-Visible**: Any behavior changes are documented

## Verdict
- **ready**: All checks pass, safe to ship
- **not_ready**: Blocking issues exist
- **needs_review**: Some checks need human review (e.g., auth changes)
