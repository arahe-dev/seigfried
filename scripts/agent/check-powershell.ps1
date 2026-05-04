# check-powershell.ps1 — Parse PS1 files and report syntax errors
param(
    [switch]$ExitOnFail
)

$ErrorActionPreference = "Continue"
$failed = @()
$passed = @()

$ps1Files = Get-ChildItem -Path "scripts/agent" -Filter "*.ps1" -ErrorAction SilentlyContinue

if (-not $ps1Files) {
    Write-Output "WARN: No PS1 files found in scripts/agent/"
    exit 0
}

foreach ($file in $ps1Files) {
    try {
        $content = Get-Content $file.FullName -Raw -ErrorAction Stop
        $tokens = $null
        $errors = $null
        $null = [System.Management.Automation.PSParser]::Tokenize($content, [ref]$errors)
        if ($errors -and $errors.Count -gt 0) {
            $errList = ($errors | ForEach-Object { $_.Message }) -join "; "
            $failed += "$($file.Name) — $errList"
            Write-Output "FAIL: $($file.Name) — $errList"
        }
        else {
            $passed += $file.Name
            Write-Output "PASS: $($file.Name)"
        }
    }
    catch {
        $failed += "$($file.Name) — $($_.Exception.Message)"
        Write-Output "FAIL: $($file.Name) — $($_.Exception.Message)"
    }
}

Write-Output ""
Write-Output "=== PowerShell Syntax Check Summary ==="
Write-Output "Passed: $($passed.Count)"
Write-Output "Failed: $($failed.Count)"

if ($ExitOnFail -and $failed.Count -gt 0) {
    exit 1
}

exit 0
