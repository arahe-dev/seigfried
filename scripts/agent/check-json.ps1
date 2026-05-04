# check-json.ps1 — Validate JSON files for structural correctness
param(
    [switch]$SkipSchema,
    [switch]$ExitOnFail
)

$ErrorActionPreference = "Continue"
$failed = @()
$passed = @()
$skipped = @()

$jsonFiles = @(
    ".agent/state.json",
    ".agent/config.json"
)

# Add schema files if not skipped
if (-not $SkipSchema) {
    $schemaFiles = Get-ChildItem -Path ".agent/schema" -Filter "*.json" -ErrorAction SilentlyContinue
    foreach ($sf in $schemaFiles) {
        $jsonFiles += $sf.FullName
    }
}

# Add latest run status if present
$latestRun = Get-ChildItem -Path ".agent/runs" -Directory -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
if ($latestRun) {
    $statusFile = Join-Path $latestRun.FullName "status.json"
    if (Test-Path $statusFile) {
        $jsonFiles += $statusFile
    }
}

foreach ($file in $jsonFiles) {
    if (-not (Test-Path $file)) {
        $skipped += "$file — not found"
        continue
    }
    try {
        $content = Get-Content $file -Raw -ErrorAction Stop
        $null = $content | ConvertFrom-Json -ErrorAction Stop
        $passed += "$file — valid JSON"
        Write-Output "PASS: $file"
    }
    catch {
        $errMsg = $_.Exception.Message
        $failed += "$file — $errMsg"
        Write-Output "FAIL: $file — $errMsg"
    }
}

Write-Output ""
Write-Output "=== JSON Check Summary ==="
Write-Output "Passed: $($passed.Count)"
Write-Output "Failed: $($failed.Count)"
Write-Output "Skipped: $($skipped.Count)"

if ($ExitOnFail -and $failed.Count -gt 0) {
    exit 1
}

exit 0
