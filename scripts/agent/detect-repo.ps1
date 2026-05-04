# detect-repo.ps1 — Detect repository type and write detection report
param(
    [switch]$VerboseOutput
)

$repoRoot = Get-Location
$repoName = Split-Path -Leaf $repoRoot

$detection = @{
    type = "unknown/general"
    confidence = "high"
    evidence = @()
    safe_commands = @()
    dangerous_commands = @()
    recommended_verification = @(
        "Get-ChildItem -Recurse",
        "scripts/agent/check-json.ps1",
        "scripts/agent/check-powershell.ps1"
    )
    features = @{
        has_package_json = $false
        has_cargo_toml = $false
        has_pyproject_toml = $false
        has_ps1_scripts = $false
        has_typescript = $false
        has_rust = $false
        has_python = $false
        has_node = $false
        is_git_repo = $false
    }
}

# Check for package.json (Node/JS projects)
if (Test-Path "package.json") {
    $detection.features.has_package_json = $true
    $detection.features.has_node = $true
    $pkg = Get-Content "package.json" -Raw | ConvertFrom-Json
    $deps = @{}
    if ($pkg.dependencies) { foreach ($k in $pkg.dependencies.PSObject.Properties.Name) { $deps[$k] = $true } }
    if ($pkg.devDependencies) { foreach ($k in $pkg.devDependencies.PSObject.Properties.Name) { $deps[$k] = $true } }

    # Check for paper-recall signatures
    if ($deps.Contains("react") -or $deps.Contains("vite") -or $deps.Contains("typescript") -or
        $deps.Contains("excalidraw") -or $deps.Contains("@excalidraw/excalidraw")) {
        $detection.type = "paper-recall"
        $detection.confidence = "medium"
        $detection.evidence += "package.json contains React/Vite/TypeScript/Excalidraw dependencies"
        $detection.safe_commands += "npm run lint"
        $detection.safe_commands += "npm run build"
        if ($pkg.scripts -and $pkg.scripts.PSObject.Properties.Name -contains "test") {
            $detection.safe_commands += "npm test"
        }
    }

    # Check package scripts for any lint/build/test
    if ($pkg.scripts) {
        foreach ($scriptName in $pkg.scripts.PSObject.Properties.Name) {
            if ($scriptName -match "lint|build|test|check") {
                if ($detection.safe_commands -notcontains "npm run $scriptName") {
                    $detection.safe_commands += "npm run $scriptName"
                }
            }
        }
    }
}

# Check for Cargo.toml (Rust projects)
if (Test-Path "Cargo.toml") {
    $detection.features.has_cargo_toml = $true
    $detection.features.has_rust = $true
    $cargoContent = Get-Content "Cargo.toml" -Raw
    
    $detection.safe_commands += "cargo fmt --check"
    $detection.safe_commands += "cargo check"
    $detection.safe_commands += "cargo test"

    # Check for signal project signatures
    if ($cargoContent -match "signal" -and ($cargoContent -match "axum" -or $cargoContent -match "tokio" -or $cargoContent -match "rusqlite")) {
        $detection.type = "signal"
        $detection.confidence = "high"
        $detection.evidence += "Cargo.toml references signal + Axum/Tokio/rusqlite"
        $detection.dangerous_commands += "cargo build --release (long, use only when needed)"
    }
}

# Check for pyproject.toml (Python projects)
if (Test-Path "pyproject.toml") {
    $detection.features.has_pyproject_toml = $true
    $detection.features.has_python = $true
    $detection.safe_commands += "python -m pytest"
}

# Check for PS1 scripts (PowerShell projects)
$ps1Files = Get-ChildItem -Recurse -Filter "*.ps1" -ErrorAction SilentlyContinue
if ($ps1Files) {
    $detection.features.has_ps1_scripts = $true
    foreach ($f in $ps1Files) {
        $content = Get-Content $f.FullName -Raw -ErrorAction SilentlyContinue
        if ($content -match "piqwen|llama\.cpp|llama-server|Qwen|GBNF|ngram") {
            $detection.type = "piqwen-experimental"
            $detection.confidence = "medium"
            $detection.evidence += "$($f.Name) references piqwen/llama.cpp/Qwen"
        }
        if ($content -match "ivy|hot-session|tool.?call|benchmark|memory.*inject") {
            if ($detection.type -eq "piqwen-experimental") {
                # Could also be ivy
            } else {
                $detection.type = "ivy"
                $detection.confidence = "medium"
                $detection.evidence += "$($f.Name) references ivy/hot-session/benchmark"
            }
        }
    }
}

# Check for TypeScript files
$tsFiles = Get-ChildItem -Recurse -Include "*.ts","*.tsx" -ErrorAction SilentlyContinue
if ($tsFiles) {
    $detection.features.has_typescript = $true
}

# Check for .git
if (Test-Path ".git") {
    $detection.features.is_git_repo = $true
}

# Write report
$reportDir = ".agent/reports"
if (-not (Test-Path $reportDir)) { New-Item -ItemType Directory -Path $reportDir -Force | Out-Null }

$reportContent = @"
# Repo Detection Report

**Generated:** $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
**Repo:** $repoName

## Detected Type

**$($detection.type)** (confidence: $($detection.confidence))

## Evidence

$($detection.evidence -join "`n" -replace "^", "- ")
$(
if ($detection.evidence.Count -eq 0) {
    "- No project-specific markers found — clean/unknown workspace"
}
)

## Detected Commands

### Safe Commands
$($detection.safe_commands -join "`n" -replace "^", "- ")
$(
if ($detection.safe_commands.Count -eq 0) {
    "- No project-specific safe commands detected"
}
)

### Dangerous Commands to Avoid
$($detection.dangerous_commands -join "`n" -replace "^", "- ")

## Features

$($detection.features.PSObject.Properties | ForEach-Object { "- $($_.Name): $($_.Value)" } | Out-String)

## Recommended First Goal

$(
switch ($detection.type) {
    "paper-recall" { "Run `npm run lint` and `npm run build` to verify the frontend works." }
    "piqwen-experimental" { "Run existing smoke tests before making changes." }
    "ivy" { "Run short benchmark or verification scripts to baseline." }
    "signal" { "Run `cargo fmt --check`, `cargo check`, and `cargo test`." }
    default { "Initialize a git repository. Copy this scaffold to an active project." }
}
)
"@
$reportContent | Set-Content -Path (Join-Path $reportDir "repo-detection.md")

# Write/update config.json
$config = @{
    repo_name = $repoName
    repo_type = $detection.type
    repo_type_confidence = $detection.confidence
    detected_at = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss")
    features = $detection.features
    safe_commands = $detection.safe_commands
    dangerous_commands = $detection.dangerous_commands
    recommended_verification = $detection.recommended_verification
    project_specific_rules = @{
        paper_recall = ($detection.type -eq "paper-recall")
        piqwen_experimental = ($detection.type -eq "piqwen-experimental")
        ivy = ($detection.type -eq "ivy")
        signal_protocol = ($detection.type -eq "signal")
    }
    notes = ""
}
$config | ConvertTo-Json -Depth 3 | Set-Content -Path ".agent/config.json"

if ($VerboseOutput) {
    Write-Output ($config | ConvertTo-Json -Depth 3)
}

Write-Output "REPO_TYPE=$($detection.type)"
Write-Output "CONFIDENCE=$($detection.confidence)"
