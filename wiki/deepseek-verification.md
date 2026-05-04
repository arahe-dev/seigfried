# DeepSeek V4 Flash Verification

## Overview

Optional external verification of the agent framework scaffold using DeepSeek V4 Flash. The model reviews the entire scaffold for consistency, safety, and correctness.

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DEEPSEEK_API_KEY` | (required) | API key for DeepSeek |
| `DEEPSEEK_BASE_URL` | `https://api.deepseek.com` | API endpoint |
| `DEEPSEEK_MODEL` | `deepseek-v4-flash` | Model to use |

## Usage

```powershell
# Basic run (skips if API key not set)
.\scripts\agent\deepseek-verify.ps1

# Strict mode (exit non-zero on issues)
.\scripts\agent\deepseek-verify.ps1 -Strict

# Custom model
.\scripts\agent\deepseek-verify.ps1 -Model "deepseek-chat"

# Custom endpoint
.\scripts\agent\deepseek-verify.ps1 -BaseUrl "https://custom.api.com"
```

## What Gets Verified

The script collects these artifacts and sends them to DeepSeek:

1. `AGENTS.md`
2. `opencode.jsonc`
3. Key agent prompts (director, patcher, reviewer, security-auditor, repo-adapter)
4. Repo detection report
5. Wiki index
6. PowerShell script summaries (first line of each)
7. Verification report

DeepSeek reviews for:
- Scaffold consistency (agents, commands, configs align)
- Windows compatibility (PowerShell, paths)
- Signal pings are best-effort and nonblocking
- Review gate is enforced
- Permissions are safe
- Wiki is usable
- Repo adapter is correct
- Verification commands are sensible
- No destructive defaults
- No public network exposure
- No secret leakage
- Production readiness is reasonable

## Output Files

- `.agent/reports/deepseek-v4-flash-verification.json` — structured verdict
- `.agent/reports/deepseek-v4-flash-verification.md` — human-readable report

## Verdict Format

```json
{
  "verdict": "pass" | "pass_with_notes" | "blocked",
  "blocking_issues": [
    {
      "area": "category",
      "issue": "description",
      "evidence": "specific file or pattern",
      "suggested_fix": "how to resolve"
    }
  ],
  "notes": ["informational notes"],
  "recommended_fixes": ["suggestions"]
}
```

## Strict vs Non-Strict

- **Non-strict (default):** Exits 0 even if blocked or parse failure. Records all results.
- **Strict:** Exits non-zero on blocked verdict, parse failure, or API failure.

## Troubleshooting

**API key not set:**
```powershell
$env:DEEPSEEK_API_KEY = "sk-your-key-here"
```

**JSON parse failure:**
- The raw response is saved to the report files
- Check the response for markdown fences or extra whitespace
- Non-strict mode exits 0 even on parse failure

**API timeout/error:**
- Check network connectivity
- Verify `DEEPSEEK_BASE_URL` is correct
- Non-strict mode exits 0 on API errors
