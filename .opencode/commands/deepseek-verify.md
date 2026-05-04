# /deepseek-verify — External Verification

Runs DeepSeek V4 Flash verification against the scaffold.

**Agent:** none (uses `scripts/agent/deepseek-verify.ps1`)

**Workflow:**
1. Collects AGENTS.md, opencode.jsonc, agent prompts, wiki
2. Sends to DeepSeek V4 Flash API
3. Parses JSON verdict
4. Saves reports to `.agent/reports/`

**Usage:**
```
> deepseek-verify
```

**Options:**
- `-Strict`: Exit non-zero on any issue

**Output:**
- `.agent/reports/deepseek-v4-flash-verification.json`
- `.agent/reports/deepseek-v4-flash-verification.md`
