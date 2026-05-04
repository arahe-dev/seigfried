# Signal Notifications

## Purpose
Best-effort milestone pings to a local Signal daemon.

## When to Use
- Major workflow milestones
- Goal start/completion
- Review gate events
- Setup blocked notifications

## Configuration
Environment variables:
- `SIGNAL_SERVER` — default `http://127.0.0.1:8791`
- `SIGNAL_TOKEN` — default `dev-token`
- `SIGNAL_PROJECT` — default current repo folder name
- `SIGNAL_AGENT_ID` — default `agent-framework`

## CLI Detection
Auto-detects Signal CLI at:
- `.\dist\signal\signal-cli.exe`
- `.\target\release\signal-cli.exe`
- `..\signal\dist\signal\signal-cli.exe`
- `..\signal\target\release\signal-cli.exe`
- Any `signal-cli.exe` under current repo or sibling `signal` repo

## Behavior
- Best-effort: exit 0 even if Signal is unavailable
- Nonblocking: does not wait for response
- Logs all attempts to `.agent/reports/signal-notification-log.md`
- Never prints or stores tokens
- If `-Strict` is passed, exit non-zero on failure

## Notification Format
Title: `[agent-framework] <milestone>`
Body:
- repo: <name>
- run_id: <id>
- phase: <current>
- status: <status>
- next_action: <action>
