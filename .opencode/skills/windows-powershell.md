# Windows PowerShell

## Purpose
Guidelines for writing and running scripts on Windows PowerShell.

## When to Use
- Any script creation or execution
- Any command that differs from Unix/bash
- Cross-platform compatibility checks

## Rules
1. Use `param(...)` blocks for all scripts
2. Use `Set-StrictMode -Version Latest` where feasible without making scripts brittle
3. Prefer `Join-Path` over string concatenation for paths
4. Use `Test-Path` before creating files/directories
5. Use `$LASTEXITCODE` to check external command success (not `$?`)
6. Quote paths with spaces: `"`path with spaces`"`
7. Use `Write-Output` for data, `Write-Host` for user messages, `Write-Error` for errors
8. Never use `&&` chaining (not supported in Windows PowerShell 5.1)
9. Use `; if ($LASTEXITCODE -eq 0) { ... }` for conditional chaining
10. Avoid `curl.exe` — use `Invoke-RestMethod` or `Invoke-WebRequest`
11. Use `Get-ChildItem` not `ls` for scripting (though `ls` is an alias)
12. Use `Select-String` not `grep` for scripting

## Common Pitfalls
- `$?` is unreliable for native commands — use `$LASTEXITCODE`
- `&&` and `||` do not work in Windows PowerShell 5.1
- Path separator is `\` on Windows (but `/` works in most tools)
- Encoding: prefer UTF8 with BOM for PS1 files, UTF8 without BOM for others
