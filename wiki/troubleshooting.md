# Troubleshooting

## OpenCode Commands Not Found

The slash commands (`/goal`, `/scout`, etc.) are defined in `.opencode/commands/`. If your harness doesn't support custom slash commands:

- Use the PowerShell scripts directly: `.\scripts\agent\run-goal.ps1`
- Describe the task to the AI and reference the agent prompts manually
- Most harnesses will read AGENTS.md and understand the workflow

## PowerShell Execution Policy

If you see `cannot be loaded because running scripts is disabled`:

```powershell
# Check current policy
Get-ExecutionPolicy

# Allow local scripts (recommended)
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

## Signal CLI Not Found

Expected behavior. Signal notifications are best-effort.

To enable Signal notifications:
1. Build the Signal project: `cd ..\signal && cargo build --release`
2. The CLI will be at `..\signal\target\release\signal-cli.exe`
3. Start the Signal daemon locally
4. Set `$env:SIGNAL_TOKEN` if not using the default `dev-token`

The framework functions fully without Signal.

## DeepSeek API Key Missing

Expected behavior. DeepSeek verification is optional.

```powershell
$env:DEEPSEEK_API_KEY = "sk-your-key-here"
.\scripts\agent\deepseek-verify.ps1
```

The framework functions fully without DeepSeek verification.

## JSON Validation Failure

If `check-json.ps1` reports failures:

```powershell
# Inspect the failing file
Get-Content .agent/state.json

# Common issues:
# - Missing comma between properties
# - Extra trailing comma
# - Unquoted property names
# - Comments in JSON (not supported — use .jsonc for comments)
```

## Repo Detection Unknown

If the repo is classified as `unknown/general`:

- This is fine for clean workspaces
- For project repos, check that marker files exist (`package.json`, `Cargo.toml`, etc.)
- Re-run detection: `.\scripts\agent\detect-repo.ps1`
- Add detection rules to the script if needed

## Tests Too Long or Failing

If verification runs too long:

```powershell
# Skip long-running commands
.\scripts\agent\run-verify.ps1 -SkipLong

# Skip build commands
.\scripts\agent\run-verify.ps1 -NoMutate
```

## Git Not Initialized

```powershell
git init
git add .
git commit -m "Initial framework scaffold"
```

## Run Directory Not Found

If scripts complain about missing run directories:

```powershell
# Create a new run
.\scripts\agent\new-run.ps1 -GoalTitle "Manual run" -Objective "Exploratory"

# Or specify directly
.\scripts\agent\run-verify.ps1 -RunDir ".agent/runs/manual-check"
```

## OpenCode JSONC Parsing

`opencode.jsonc` uses JSON with comments. If your harness doesn't support comments:

- Remove comments or convert to standard JSON
- The comments are informational; removing them doesn't change behavior

## Portability Issues

This scaffold is designed for Windows + PowerShell + OpenCode. For other environments:

- **Linux/macOS:** Convert PS1 scripts to bash, adjust path separators
- **Other harnesses:** AGENTS.md is portable; adapt `.opencode/` configs as needed
- **No harness:** Use the PowerShell scripts directly
