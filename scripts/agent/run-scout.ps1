# run-scout.ps1 — Read-only codebase exploration
param(
    [string]$Goal = "Explore the codebase structure",
    [string]$RunDir = ""
)

$ErrorActionPreference = "Continue"

if ($RunDir -eq "") {
    $latest = Get-ChildItem -Path ".agent/runs" -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
    if ($latest) { $RunDir = $latest.FullName } else { $RunDir = ".agent/runs/scout-manual" }
}

if (-not (Test-Path $RunDir)) {
    New-Item -ItemType Directory -Path $RunDir -Force | Out-Null
}

Write-Output "=== Scout: $Goal ==="
Write-Output ""

# Basic repo exploration
Write-Output "--- File Tree (top-level) ---"
Get-ChildItem -Depth 1 | ForEach-Object {
    $prefix = if ($_.PSIsContainer) { "[DIR] " } else { "[FILE]" }
    Write-Output "  $prefix$($_.Name)"
}

Write-Output ""
Write-Output "--- File Types ---"
Get-ChildItem -Recurse -File -ErrorAction SilentlyContinue | Group-Object Extension | Sort-Object Count -Descending | Select-Object -First 10 | ForEach-Object {
    Write-Output "  $($_.Name): $($_.Count) files"
}

Write-Output ""
Write-Output "--- Key Files ---"
@("package.json", "Cargo.toml", "pyproject.toml", "README.md", "AGENTS.md") | ForEach-Object {
    if (Test-Path $_) {
        Write-Output "  Found: $_"
        # Show first few lines
        $lines = Get-Content $_ -TotalCount 5
        foreach ($l in $lines) { Write-Output "    $l" }
    } else {
        Write-Output "  Missing: $_"
    }
}

Write-Output ""
Write-Output "--- Git Status ---"
git status --short 2>&1 | Write-Output

Write-Output ""
Write-Output "=== Scout Complete ==="
Write-Output "Run 'plan' to create a patch plan from these findings."
Write-Output "Run directory: $RunDir"

# Record event
$eventScript = Join-Path "scripts/agent" "write-run-event.ps1"
if (Test-Path $eventScript) {
    & $eventScript -RunDir $RunDir -Type "scout" -Message "Scout completed for: $Goal"
}
