# Discord Webhook Delivery Utility
# Part of 'Discord-AI-Dispatcher'
# Version: 1.0.0

function Send-DiscordWebhook {
    param(
        [Parameter(Mandatory=$true)]
        [string]$WebhookUrl,
        [Parameter(Mandatory=$true)]
        [string]$Content
    )

    if ([string]::IsNullOrWhiteSpace($Content)) { return }

    # Basic markdown cleanup if needed
    $SafeContent = $Content -replace '^```json\s*', '' -replace '\s*```$', ''

    $Payload = @{ content = $SafeContent } | ConvertTo-Json
    try {
        Invoke-RestMethod -Uri $WebhookUrl -Method Post -Body $Payload -ContentType "application/json"
    }
    catch {
        Write-Error "Webhook delivery failed: $_"
    }
}
