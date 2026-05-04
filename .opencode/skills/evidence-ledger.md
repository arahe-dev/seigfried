# Evidence Ledger

## Purpose
Enforce that every claim, finding, or assertion by an agent must be backed by a specific file path and line number (or command output artifact).

## When to Use
- Scout is exploring the codebase
- Benchmark-analyst is reviewing benchmark results
- Security-auditor is reporting findings
- Any agent making claims about code behavior

## Rules
1. Every claim must cite: `file:line` or `command:result_path`
2. Never infer behavior without file evidence
3. If evidence is ambiguous, state the ambiguity
4. Group evidence by relevance to the goal

## Format

```
EVIDENCE LEDGER
- Claim: <what you assert>
  Evidence: <file:line> or <command output path>
  Confidence: high|medium|low

- Claim: <what you assert>
  Evidence: <file:line>
  Confidence: high|medium|low
```
