# Verification

## Commands Discovered

Since this is a clean workspace with no project code, only generic verification is available:

| Command | Status | Notes |
|---------|--------|-------|
| `check-json.ps1` | Available | Validates JSON structure in state, config, schemas |
| `check-powershell.ps1` | Available | Checks PS1 script syntax |
| `git status` | Unavailable | No git repository initialized |

## Verification Commands by Project Type

### paper-recall (Node/TypeScript)
```
npm run lint       # ESLint/TS compiler check
npm run build      # Vite production build
npm test           # If test script exists
```

### signal (Rust)
```
cargo fmt --check  # Format check
cargo check        # Type check (no artifacts)
cargo test         # Run tests
```

### piqwen-experimental / ivy
```
python -m pytest   # If pytest present
# Smoke tests only — do not run long benchmarks unless requested
```

### General (all projects)
```
scripts/agent/check-json.ps1
scripts/agent/check-powershell.ps1
```

## Running Verification

```
# From harness
> verify

# Direct PowerShell
.\scripts\agent\run-verify.ps1

# Skip commands that write build artifacts
.\scripts\agent\run-verify.ps1 -NoMutate

# Skip long-running tests
.\scripts\agent\run-verify.ps1 -SkipLong
```

## Verification Output

Results are saved to:
- `.agent/reports/latest-verification.md` — human-readable report
- `.agent/runs/<run-id>/03-verification.md` — per-run artifact

## Interpreting Results

- **Pass:** Command completed with exit code 0
- **Fail:** Command completed with non-zero exit code
- **Skip:** Command was skipped (NoMutate, SkipLong, or not applicable)

Failures should be investigated before proceeding past the review gate.
