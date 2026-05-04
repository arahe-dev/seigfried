# Bounded Patch

## Purpose
Ensure patches are minimal, focused, and safe. Prevent scope creep.

## When to Use
- Patcher is implementing a change
- Planner is scoping work
- Any agent proposing code modifications

## Rules
1. Fewest files possible (prefer 1-3 files)
2. No unrelated refactors
3. No new dependencies without explicit justification
4. Preserve existing code conventions
5. Include rollback notes
6. Verify the change does exactly what is needed — nothing more

## Anti-Patterns
- "While I'm here" refactors
- Adding new utility files unrelated to the goal
- Changing formatting in files not related to the change
- Adding dependencies "just in case"
- Broad rewrites of working code

## Output Format in Patch Plan
```
SCOPE: <small|medium|large>
FILES: <count>
CHANGES: <one-line per file>
JUSTIFICATION: <why these changes are sufficient>
ROLLBACK: <how to undo>
```
