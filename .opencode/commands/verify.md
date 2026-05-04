# /verify — Run Verification

Runs safe verification commands (lint, build, test).

**Agent:** test-runner

**Workflow:**
1. Test-runner discovers safe commands from repo adapter
2. Runs lint, build, test commands
3. Parses output
4. Produces verification report

**Usage:**
```
> verify
```

**Options:**
- `-NoMutate`: Skip commands that write artifacts (e.g., cargo build)
- `-SkipLong`: Skip long-running tests or benchmarks

**Output:**
- Commands run, pass/fail/skip counts, details
