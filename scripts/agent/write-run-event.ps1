# write-run-event.ps1 — Append a JSONL event to a run's events.jsonl
param(
    [Parameter(Mandatory=$true)]
    [string]$RunDir,

    [Parameter(Mandatory=$true)]
    [string]$Type,

    [Parameter(Mandatory=$true)]
    [string]$Message,

    [string]$Data = ""
)

$eventsFile = Join-Path $RunDir "events.jsonl"
$event = @{
    timestamp = (Get-Date -Format "yyyy-MM-ddTHH:mm:ss.fff")
    type = $Type
    message = $Message
    data = $Data
}
$eventLine = ($event | ConvertTo-Json -Compress)
Add-Content -Path $eventsFile -Value $eventLine
Write-Output "EVENT: $Type — $Message"
