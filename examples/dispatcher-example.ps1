# Hybrid AI Dispatcher Example
# Part of 'Discord-AI-Dispatcher'
# Architecture: Tier 1 (Hard Overrides) -> Tier 2 (AI AI Bifurcation)

param(
    [string]$QueueFile = "./pending-alerts.json",
    [string]$WebhookConfig = "./config/webhooks.json"
)

# 1. Initialize Library
# Ensure paths match your deployment structure
. "../lib/Invoke-OllamaFormat.ps1"
. "../lib/Send-DiscordWebhook.ps1"

# 2. Load Configuration and Queue
if (-not (Test-Path $QueueFile)) { exit }
$Webhooks = Get-Content $WebhookConfig | ConvertFrom-Json
$Queue = Get-Content $QueueFile | ConvertFrom-Json

# 3. Process with Hybrid Routing
foreach ($alert in $Queue.alerts) {
    $Category = $null
    $Message = $null
    $Payload = $alert | ConvertTo-Json -Depth 10

    # --- TIER 1: Hard Overrides (Heuristics) ---
    # Define keywords that specify a channel with 100% certainty
    $ProjectKeywords = "Designing|Spotting|Project|Milestone|In-Progress|General Update"
    $ValidMachines = @("H1", "H2", "H3", "H4", "K1")
    
    $isProjectByMachine = [string]::IsNullOrWhiteSpace($alert.machineName) -or ($alert.machineName -ne "N/A" -and $ValidMachines -notcontains $alert.machineName)
    $isProjectByStatus = $alert.status -match $ProjectKeywords

    if ($isProjectByMachine -or $isProjectByStatus) {
        $Category = "PROJECT"
        # Tier 1 fallback still uses AI for formatting, but skips bifurcation logic
        $Message = Invoke-OllamaFormat -JsonContent $Payload -PromptTemplate "Format this project update."
    } else {
        # --- TIER 2: AI Bifurcation (Reasoning) ---
        $Bifurcation = Invoke-OllamaBifurcate -JsonContent $Payload -PromptTemplate "Route and format this event."
        $Category = $Bifurcation.category
        $Message = $Bifurcation.message
    }

    # 4. Deliver based on Category
    $TargetWebhook = $Webhooks.default
    if ($Category -eq "PROJECT") { $TargetWebhook = $Webhooks.project }
    elseif ($Category -eq "QUALITY") { $TargetWebhook = $Webhooks.quality }
    
    Send-DiscordWebhook -WebhookUrl $TargetWebhook -Content $Message
    Write-Output "Delivered alert as $Category"
}

# 5. Clear Queue
$Queue.alerts = @()
$Queue | ConvertTo-Json -Depth 10 | Out-File $QueueFile -Encoding utf8
