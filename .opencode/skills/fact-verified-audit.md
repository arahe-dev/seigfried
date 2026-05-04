# Fact-Verified Audit

## Purpose
Audit claims against actual file evidence. Do not trust broad statements. Verify each claim directly.

## When to Use
- Security-auditor reviewing code
- Benchmark-analyst reviewing claims
- Reviewer checking patcher claims
- Any verification that requires checking assertions against source

## Rules
1. Read the actual file, not just a summary
2. Verify every claim made by a prior agent
3. If a claim cannot be verified, flag it
4. Do not repeat unverified claims
5. Cite exact file:line for every verification

## Process
1. Collect all claims from prior agent output
2. For each claim: read the relevant file(s)
3. Mark each claim: verified | unverified | contradicted
4. Report all unverified or contradicted claims

## Output Format
```
FACT-VERIFIED AUDIT
- Total claims: <count>
- Verified: <count>
- Unverified: <count>
- Contradicted: <count>

UNVERIFIED CLAIMS:
- <claim>: <why unverified>

CONTRADICTED CLAIMS:
- <claim>: <file:line showing contradiction>
```
