# Signal Notifications

## Overview

Best-effort milestone pings to a local Signal daemon. Nonblocking. Logs all attempts.

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `SIGNAL_SERVER` | `http://127.0.0.1:8791` | Signal daemon address |
| `SIGNAL_TOKEN` | `dev-token` | API token (never commit real tokens) |
| `SIGNAL_PROJECT` | Current folder name | Project identifier |
| `SIGNAL_AGENT_ID` | `agent-framework` | Sender identifier |

## CLI Detection

The script auto-detects Signal CLI at:
- `.\dist\signal\signal-cli.exe`
- `.\target\release\signal-cli.exe`
- `..\signal\dist\signal\signal-cli.exe`
- `..\signal\target\release\signal-cli.exe`
- Any `signal-cli.exe` under current repo or sibling `signal` repo (depth 3-4)

## Fallback Behavior

If Signal CLI is not found:
- Logs "skipped" to notification log
- Exits 0
- Continues normally

If Signal CLI is found but command fails:
- Logs failure to notification log
- Exits 0 unless `-Strict` is passed
- Continues normally

## Usage

```powershell
# Basic ping
.\scripts\agent\signal-notify.ps1 -Milestone "Build complete"

# With details
.\scripts\agent\signal-notify.ps1 `
    -Milestone "Review passed" `
    -RunId "run-20260505-012855" `
    -Phase "review" `
    -Status "pass" `
    -NextAction "merge"

# Strict mode (exit non-zero on failure)
.\scripts\agent\signal-notify.ps1 -Milestone "Critical alert" -Strict
```

## Notification Format

Sent to Signal:
```
Title: [agent-framework] <milestone>
Body:
  repo: <name>
  run_id: <id>
  phase: <current>
  status: <status>
  next_action: <action>
```

## Log

All attempts are logged to: `.agent/reports/signal-notification-log.md`

## Milestones

Standard milestones:
1. Scaffold started
2. Repository inspection complete
3. Repo adapter selected
4. Core agent prompts created
5. OpenCode config created
6. PowerShell scripts created
7. Wiki created
8. DeepSeek verification lane created
9. Local verification started
10. Local verification completed
11. Review gate initialized
12. Final setup completed
13. Setup blocked

## Troubleshooting

**Signal CLI not found:**
- Build the Signal project: `cd ../signal && cargo build --release`
- The CLI will be at `target/release/signal-cli.exe`

**Connection refused:**
- Ensure the Signal daemon is running
- Check `SIGNAL_SERVER` matches the daemon address
- Default: `http://127.0.0.1:8791`

**No tokens:**
- The script uses `dev-token` by default
- Set `SIGNAL_TOKEN` for production use
- Never commit real tokens to the repo
