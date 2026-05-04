# signal-notify.ps1 — Best-effort milestone ping to local Signal daemon
param(
    [Parameter(Mandatory=$true)]
    [string]$Milestone,

    [string]$RunId = "N/A",
    [string]$Phase = "unknown",
    [string]$Status = "ok",
    [string]$NextAction = "continue",
    [switch]$Strict
)

$ErrorActionPreference = "Continue"

# Configuration
$signalServer = if ($env:SIGNAL_SERVER) { $env:SIGNAL_SERVER } else { "http://127.0.0.1:8791" }
$signalToken = if ($env:SIGNAL_TOKEN) { $env:SIGNAL_TOKEN } else { "dev-token" }
$signalProject = if ($env:SIGNAL_PROJECT) { $env:SIGNAL_PROJECT } else { Split-Path -Leaf (Get-Location) }
$signalAgentId = if ($env:SIGNAL_AGENT_ID) { $env:SIGNAL_AGENT_ID } else { "agent-framework" }

$logDir = ".agent/reports"
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir -Force | Out-Null }
$logFile = Join-Path $logDir "signal-notification-log.md"

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

# Notification format
$body = @"
repo: $signalProject
run_id: $RunId
phase: $Phase
status: $Status
next_action: $NextAction
"@

$title = "[$signalAgentId] $Milestone"

# Log attempt
$logEntry = @"

| $timestamp | $Milestone | $RunId | $Phase | $Status | $NextAction | pending |
"@
Add-Content -Path $logFile -Value $logEntry

# Try to find Signal CLI
function Find-SignalCli {
    $candidates = @(
        ".\dist\signal\signal-cli.exe",
        ".\target\release\signal-cli.exe",
        "..\signal\dist\signal\signal-cli.exe",
        "..\signal\target\release\signal-cli.exe"
    )

    # Check specific candidates
    foreach ($c in $candidates) {
        if (Test-Path $c) { return (Resolve-Path $c).Path }
    }

    # Check current repo for signal-cli.exe
    $found = Get-ChildItem -Recurse -Filter "signal-cli.exe" -Depth 3 -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($found) { return $found.FullName }

    # Check sibling signal repo
    $siblingSignal = Join-Path ".." "signal"
    if (Test-Path $siblingSignal) {
        $found = Get-ChildItem -Path $siblingSignal -Recurse -Filter "signal-cli.exe" -Depth 4 -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($found) { return $found.FullName }
    }

    return $null
}

$signalCli = Find-SignalCli

if ($signalCli) {
    Write-Output "Signal CLI found: $signalCli"

    # Check help to determine available commands
    $helpOutput = & $signalCli --help 2>&1
    $hasSend = $helpOutput -match "send"

    if ($hasSend) {
        # Prefer send command
        try {
            $sendOutput = & $signalCli send --title $title --body $body --server $signalServer --token $signalToken 2>&1
            if ($LASTEXITCODE -eq 0) {
                Write-Output "Signal ping sent: $title"
                $logResult = "sent"
            }
            else {
                Write-Output "Signal send failed: $sendOutput"
                $logResult = "failed: $sendOutput"
            }
        }
        catch {
            Write-Output "Signal send error: $($_.Exception.Message)"
            $logResult = "error: $($_.Exception.Message)"
        }
    }
    else {
        # Try ask with short timeout
        $hasAsk = $helpOutput -match "ask"
        if ($hasAsk) {
            try {
                $askOutput = & $signalCli ask --title $title --body $body --server $signalServer --token $signalToken --timeout 5 2>&1
                if ($LASTEXITCODE -eq 0) {
                    Write-Output "Signal ask sent: $title"
                    $logResult = "sent (ask)"
                }
                else {
                    Write-Output "Signal ask failed: $askOutput"
                    $logResult = "failed: $askOutput"
                }
            }
            catch {
                Write-Output "Signal ask error: $($_.Exception.Message)"
                $logResult = "error: $($_.Exception.Message)"
            }
        }
        else {
            Write-Output "Signal CLI does not support 'send' or 'ask'. Skipping."
            $logResult = "skipped: unsupported CLI"
        }
    }
}
else {
    Write-Output "Signal CLI not found. Skipping notification."
    $logResult = "skipped: CLI not found"
}

# Update log entry status
$logEntryUpdated = $logEntry -replace "pending", $logResult
(Get-Content $logFile -Raw) -replace [regex]::Escape($logEntry), $logEntryUpdated | Set-Content $logFile

if ($Strict -and $logResult -match "failed|error") {
    Write-Error "STRICT: Signal notification failed."
    exit 1
}

exit 0
