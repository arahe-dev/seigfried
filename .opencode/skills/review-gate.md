# Review Gate

## Purpose
Enforce that no code change is marked complete without independent review.

## When to Use
- Patcher has finished implementing changes
- A run is nearing completion
- Any code modification workflow

## Rules
1. Patcher sets `needs_review = true` after implementing changes
2. Patcher cannot mark the task complete
3. Reviewer must inspect the diff
4. Reviewer outputs: `REVIEW_VERDICT: pass | pass_with_notes | blocked`
5. If blocked: director must stop and state the blocker
6. If pass or pass_with_notes: director can mark complete

## Verdict Meanings
- **pass**: Change is correct, safe, and complete. Ready to close.
- **pass_with_notes**: Change is acceptable but has non-blocking concerns. Director should note them.
- **blocked**: Change has issues that must be fixed. Do not proceed. State the blocker clearly.

## Edge Cases
- Trivial changes (typos, formatting) still need review
- If no reviewer is available, director must state that review was not performed
- Review can be deferred but the task remains `needs_review = true`
