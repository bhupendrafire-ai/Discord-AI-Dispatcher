# Reference Poller Example
# Part of 'Discord-AI-Dispatcher'
# Logic: Poll API -> Save JSON to Queue -> Hand-off to Dispatcher

param(
    [string]$ApiUrl = "http://your-internal-api/events",
    [string]$StateFile = "./state.json",
    [string]$QueueFile = "./pending-alerts.json"
)

# 1. State Management (Fetch Last Timestamp)
$State = if (Test-Path $StateFile) { Get-Content $StateFile | ConvertFrom-Json } else { @{ lastChecked = (Get-Date).AddDays(-1).ToString('o') } }
$LastTimestamp = $State.lastChecked

# 2. Ingest Data (API Poll)
try {
    $Payload = @{ since = $LastTimestamp } | ConvertTo-Json
    $NewEvents = Invoke-RestMethod -Uri $ApiUrl -Method Post -Body $Payload -ContentType "application/json"
    Write-Output "Captured $($NewEvents.Count) new events."
} catch {
    Write-Error "API Poll Failed: $_"
    exit
}

# 3. Queue for AI Dispatcher
if ($NewEvents.Count -gt 0) {
    $Queue = if (Test-Path $QueueFile) { Get-Content $QueueFile | ConvertFrom-Json } else { @{ alerts = @(); generatedAt = "" } }
    $Queue.alerts += $NewEvents
    $Queue.generatedAt = (Get-Date).ToString('o')
    $Queue | ConvertTo-Json -Depth 10 | Out-File $QueueFile -Encoding utf8
    
    # Update State
    $State.lastChecked = (Get-Date).ToString('o')
    $State | ConvertTo-Json | Out-File $StateFile -Encoding utf8
}
