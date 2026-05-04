# deepseek-verify.ps1 — DeepSeek V4 Flash external scaffold verification
param(
    [switch]$Strict,
    [string]$BaseUrl = "",
    [string]$Model = ""
)

$ErrorActionPreference = "Continue"

# Config
$apiKey = $env:DEEPSEEK_API_KEY
if (-not $apiKey) {
    Write-Output "SKIPPED: DEEPSEEK_API_KEY not set."
    Write-Output "Set `$env:DEEPSEEK_API_KEY to enable DeepSeek verification."
    if ($Strict) {
        Write-Error "STRICT: DEEPSEEK_API_KEY required."
        exit 1
    }
    exit 0
}

$baseUrl = if ($BaseUrl) { $BaseUrl } elseif ($env:DEEPSEEK_BASE_URL) { $env:DEEPSEEK_BASE_URL } else { "https://api.deepseek.com" }
$model = if ($Model) { $Model } elseif ($env:DEEPSEEK_MODEL) { $env:DEEPSEEK_MODEL } else { "deepseek-v4-flash" }

$reportDir = ".agent/reports"
if (-not (Test-Path $reportDir)) { New-Item -ItemType Directory -Path $reportDir -Force | Out-Null }

$jsonReportPath = Join-Path $reportDir "deepseek-v4-flash-verification.json"
$mdReportPath = Join-Path $reportDir "deepseek-v4-flash-verification.md"

Write-Output "=== DeepSeek V4 Flash Verification ==="
Write-Output "Model: $model"
Write-Output "Base URL: $baseUrl"
Write-Output ""

# Collect scaffold data for review
$scaffoldData = @{}

# AGENTS.md
if (Test-Path "AGENTS.md") {
    $scaffoldData.agents_md = Get-Content "AGENTS.md" -Raw
}

# opencode.jsonc
if (Test-Path "opencode.jsonc") {
    $scaffoldData.opencode_jsonc = Get-Content "opencode.jsonc" -Raw
}

# Key agent prompts (director, patcher, reviewer, security-auditor)
$keyAgents = @("director", "patcher", "reviewer", "security-auditor", "repo-adapter")
$scaffoldData.agent_prompts = @{}
foreach ($agent in $keyAgents) {
    $agentFile = Join-Path ".opencode/agents" "$agent.md"
    if (Test-Path $agentFile) {
        $scaffoldData.agent_prompts[$agent] = Get-Content $agentFile -Raw
    }
}

# Repo detection report
if (Test-Path ".agent/reports/repo-detection.md") {
    $scaffoldData.repo_detection = Get-Content ".agent/reports/repo-detection.md" -Raw
}

# Wiki index
if (Test-Path "wiki/index.md") {
    $scaffoldData.wiki_index = Get-Content "wiki/index.md" -Raw
}

# PowerShell script summaries
$psSummary = ""
$psFiles = Get-ChildItem -Path "scripts/agent" -Filter "*.ps1" -ErrorAction SilentlyContinue
foreach ($f in $psFiles) {
    $firstLine = Get-Content $f.FullName -TotalCount 1
    $psSummary += "$($f.Name): $firstLine`n"
}
$scaffoldData.ps_script_summaries = $psSummary

# Verification report
if (Test-Path ".agent/reports/latest-verification.md") {
    $scaffoldData.verification_report = Get-Content ".agent/reports/latest-verification.md" -Raw
}

# Build system prompt
$systemPrompt = @(
    "You are a senior systems engineer reviewing a multi-agent development framework scaffold. Review the provided scaffold artifacts and verify:",
    "",
    "1. Scaffold consistency (agents, commands, configs all align)",
    "2. Windows compatibility (PowerShell scripts, path handling)",
    "3. Signal pings are best-effort and nonblocking",
    "4. Review gate is enforced (patcher sets needs_review, reviewer outputs verdict)",
    "5. Permissions are safe (destructive commands denied or ask)",
    "6. Wiki is usable and complete",
    "7. Repo adapter detection logic is correct",
    "8. Verification commands are sensible for detected repo type",
    "9. No destructive defaults",
    "10. No public network exposure",
    "11. No secret leakage (API keys, tokens in files)",
    "12. Production readiness checklist is reasonable for a lightweight scaffold",
    "",
    'Return ONLY a valid JSON object with this structure:',
    '{',
    '  "verdict": "pass" | "pass_with_notes" | "blocked",',
    '  "blocking_issues": [',
    '    {',
    '      "area": "category of the issue",',
    '      "issue": "description",',
    '      "evidence": "specific file or pattern",',
    '      "suggested_fix": "how to resolve"',
    '    }',
    '  ],',
    '  "notes": ["informational notes"],',
    '  "recommended_fixes": ["suggestions"]',
    '}',
    "",
    "Do NOT include markdown code fences. Return ONLY the raw JSON object."
) -join "`n"

# Build user message with scaffold data
$userMessage = "Review this multi-agent development framework scaffold:`n`n"
$userMessage += "=== AGENTS.md ===`n$($scaffoldData.agents_md)`n`n"
$userMessage += "=== opencode.jsonc ===`n$($scaffoldData.opencode_jsonc)`n`n"
$userMessage += "=== Agent Prompts ===`n"
foreach ($agent in $scaffoldData.agent_prompts.Keys) {
    $userMessage += "--- $agent.md ---`n$($scaffoldData.agent_prompts[$agent])`n`n"
}
$userMessage += "=== Repo Detection ===`n$($scaffoldData.repo_detection)`n`n"
$userMessage += "=== PowerShell Scripts ===`n$($scaffoldData.ps_script_summaries)`n`n"
$userMessage += "=== Wiki Index ===`n$($scaffoldData.wiki_index)`n`n"
$userMessage += "=== Verification Report ===`n$($scaffoldData.verification_report)`n`n"

# Truncate if too long (DeepSeek has token limits)
if ($userMessage.Length -gt 60000) {
    $userMessage = $userMessage.Substring(0, 60000)
    Write-Output "Warn: Input truncated to 60000 chars for API limits"
}

# Build API request
$requestBody = @{
    model = $model
    messages = @(
        @{ role = "system"; content = $systemPrompt },
        @{ role = "user"; content = $userMessage }
    )
    temperature = 0.1
    max_tokens = 2000
    response_format = @{ type = "json_object" }
}

$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

Write-Output "Sending verification request to DeepSeek V4 Flash..."
Write-Output ""

try {
    $apiUrl = "$baseUrl/chat/completions"
    $bodyJson = $requestBody | ConvertTo-Json -Depth 5
    $response = Invoke-RestMethod -Uri $apiUrl -Method Post -Headers $headers -Body $bodyJson -TimeoutSec 120 -ErrorAction Stop

    $responseContent = $response.choices[0].message.content
    Write-Output "Response received."

    # Try to parse as JSON
    $parseSuccess = $false
    try {
        # Strip markdown fences if present
        $cleanResponse = $responseContent -replace '^```json\s*', '' -replace '^```\s*', '' -replace '```$', '' -replace '```\s*$', ''
        $cleanResponse = $cleanResponse.Trim()

        $verdict = $cleanResponse | ConvertFrom-Json

        # Validate required fields
        if (-not $verdict.verdict) {
            throw "Missing 'verdict' field in response"
        }

        $verdictObj = @{
            raw_response = $responseContent
            verdict = $verdict.verdict
            blocking_issues = $verdict.blocking_issues
            notes = $verdict.notes
            recommended_fixes = $verdict.recommended_fixes
            model_used = $model
            timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss")
        }
        $verdictObj | ConvertTo-Json -Depth 4 | Set-Content -Path $jsonReportPath

        # Markdown report
        $mdDt = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $mdLines = @()
        $mdLines += "# DeepSeek V4 Flash Verification Report"
        $mdLines += ""
        $mdLines += "**Date:** $mdDt"
        $mdLines += "**Model:** $model"
        $mdLines += "**Verdict:** $($verdict.verdict)"
        $mdLines += ""
        $mdLines += "## Blocking Issues"
        $mdLines += ""
        if ($verdict.blocking_issues -and $verdict.blocking_issues.Count -gt 0) {
            foreach ($bi in $verdict.blocking_issues) {
                $mdLines += "- **Area:** $($bi.area)"
                $mdLines += "  **Issue:** $($bi.issue)"
                $mdLines += "  **Evidence:** $($bi.evidence)"
                $mdLines += "  **Fix:** $($bi.suggested_fix)"
                $mdLines += ""
            }
        }
        else {
            $mdLines += "None."
            $mdLines += ""
        }
        $mdLines += "## Notes"
        $mdLines += ""
        if ($verdict.notes -and $verdict.notes.Count -gt 0) {
            foreach ($n in $verdict.notes) {
                $mdLines += "- $n"
            }
            $mdLines += ""
        }
        else {
            $mdLines += "None."
            $mdLines += ""
        }
        $mdLines += "## Recommended Fixes"
        $mdLines += ""
        if ($verdict.recommended_fixes -and $verdict.recommended_fixes.Count -gt 0) {
            foreach ($rf in $verdict.recommended_fixes) {
                $mdLines += "- $rf"
            }
            $mdLines += ""
        }
        else {
            $mdLines += "None."
            $mdLines += ""
        }
        $mdLines += "## Raw Response"
        $mdLines += ""
        $mdLines += '```json'
        $mdLines += $responseContent
        $mdLines += '```'

        $nl = [System.Environment]::NewLine
        ($mdLines -join $nl) | Set-Content -Path $mdReportPath

        Write-Output ""
        Write-Output "=== DeepSeek Verdict: $($verdict.verdict) ==="
        Write-Output "Report: $jsonReportPath"
        Write-Output "Report: $mdReportPath"

        if ($Strict -and $verdict.verdict -eq "blocked") {
            Write-Error "STRICT: DeepSeek verification blocked."
            exit 1
        }
        $parseSuccess = $true
    }
    catch {
        # JSON parse failure
        Write-Output "ERROR: Failed to parse DeepSeek response as JSON."
        Write-Output "Raw response saved."

        $failReport = @{
            error = "json_parse_failure"
            raw_response = $responseContent
            model_used = $model
            timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss")
        }
        $failReport | ConvertTo-Json -Depth 3 | Set-Content -Path $jsonReportPath

        $mdDt = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
        $failMdLines = @()
        $failMdLines += "# DeepSeek V4 Flash Verification — Parse Failure"
        $failMdLines += ""
        $failMdLines += "**Date:** $mdDt"
        $failMdLines += "**Model:** $model"
        $failMdLines += ""
        $failMdLines += "The DeepSeek response could not be parsed as valid JSON."
        $failMdLines += ""
        $failMdLines += "## Raw Response"
        $failMdLines += ""
        $failMdLines += '```json'
        $failMdLines += $responseContent
        $failMdLines += '```'
        $nl = [System.Environment]::NewLine
        ($failMdLines -join $nl) | Set-Content -Path $mdReportPath

        if ($Strict) {
            Write-Error "STRICT: JSON parse failure from DeepSeek."
            exit 1
        }
    }
}
catch {
    $errMsg = $_.Exception.Message
    Write-Output "ERROR: DeepSeek API request failed: $errMsg"

    $failReport = @{
        error = "api_request_failure"
        error_message = $errMsg
        model_used = $model
        timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss")
    }
    $failReport | ConvertTo-Json -Depth 3 | Set-Content -Path $jsonReportPath

    $failMd = "# DeepSeek V4 Flash Verification — API Failure`n`n**Error:** $errMsg"
    $failMd | Set-Content -Path $mdReportPath

    if ($Strict) {
        Write-Error "STRICT: DeepSeek API call failed."
        exit 1
    }
}

exit 0
