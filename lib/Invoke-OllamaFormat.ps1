# Shared library for script-driven notifications via Ollama
# Part of 'Discord-AI-Dispatcher'
# Version: 1.0.0

function Invoke-OllamaFormat {
    param(
        [Parameter(Mandatory=$true)]
        [string]$JsonContent,
        [Parameter(Mandatory=$true)]
        [string]$PromptTemplate,
        [string]$Model = "mannix/deepseek-coder-v2-lite-instruct:iq3_xs",
        [string]$BaseUrl = "http://127.0.0.1:11434"
    )

    $Instructions = "### STRICTOR INSTRUCTIONS ###`n" +
                    "1. Process every single item in the 'JSON Data' array separately.`n" +
                    "2. Do NOT summarize or merge separate machine/project events.`n" +
                    "3. Format as a clean Discord message.`n" +
                    "4. **CRITICAL**: Use bolding for **ALL** labels (property names). Example: **Part Name**: Value.`n" +
                    "5. **CRITICAL**: NEVER output a property label without double asterisks around it.`n" +
                    "6. **CRITICAL**: End EVERY separate message with a horizontal divider (e.g., `---`) to separate it from the next post.`n" +
                    "7. No preamble or markdown code blocks for the WHOLE response, just the raw message text."

    $FinalPrompt = "$PromptTemplate`n`nJSON Data:`n$JsonContent`n`n$Instructions"

    $RequestPayload = @{
        model  = $Model
        prompt = $FinalPrompt
        stream = $false
    } | ConvertTo-Json

    try {
        $Response = Invoke-RestMethod -Uri "$BaseUrl/api/generate" -Method Post -Body $RequestPayload -ContentType "application/json" -TimeoutSec 90
        $Result = $Response.response.Trim()
        
        # Clean markdown code blocks if the model included them
        $Result = $Result -replace '^```json\s*', '' -replace '\s*```$', ''
        
        return $Result
    }
    catch {
        Write-Error "Ollama call failed: $_"
        return $null
    }
}

function Invoke-OllamaBifurcate {
    param(
        [Parameter(Mandatory=$true)]
        [string]$JsonContent,
        [Parameter(Mandatory=$true)]
        [string]$PromptTemplate,
        [string]$Model = "mannix/deepseek-coder-v2-lite-instruct:iq3_xs",
        [string]$BaseUrl = "http://127.0.0.1:11434"
    )

    $Instructions = "### AI ROUTING & BIFURCATION INSTRUCTIONS ###`n" +
                    "1. Analyze the provided machine/project event JSON with total neutrality.`n" +
                    "2. **CATEGORIZE** it into exactly one of: [VMC, QUALITY, PROJECT, EMPLOYEE, SKIP].`n" +
                    "   - **VMC**: Actual machine operations. ONLY use if a machine is actively working or a job is moving (started/completed/machining).`n" +
                    "   - **QUALITY**: Measurement results, inspection reports, PIST summaries.`n" +
                    "   - **PROJECT**: Engineering/planning work outside machines (e.g. Designing/Spotting/Project Updated).`n" +
                    "   - **EMPLOYEE**: Personal work logs.`n" +
                    "   - **SKIP**: Redundant logs.`n" +
                    "3. **FORMAT** the notification using the standard bold property style and horizontal divider (---).`n" +
                    "   - **CRITICAL**: Use bolding for **ALL** labels (property names). Example: **Part Name**: Value.`n" +
                    "   - **CRITICAL**: NEVER output a property label without double asterisks around it.`n" +
                    "4. **RESPONSE FORMAT**: You MUST respond ONLY with a raw JSON object string (no preamble, no markdown blocks). Ensure 'category' is exactly one of the values above.`n" +
                    "   { `"category`": `"VMC/QUALITY/PROJECT/EMPLOYEE/SKIP`", `"message`": `"Formatted text here`" }"

    $FinalPrompt = "Analyze this event. $PromptTemplate`n`nJSON Data:`n$JsonContent`n`n$Instructions"

    $Body = @{
        model  = $Model
        prompt = $FinalPrompt
        stream = $false
        format = "json"
    } | ConvertTo-Json

    try {
        $Response = Invoke-RestMethod -Uri "$BaseUrl/api/generate" -Method Post -Body $Body -ContentType "application/json" -TimeoutSec 90
        $RawJson = $Response.response.Trim()
        
        # Clean potential markdown wrapping
        $RawJson = $RawJson -replace '^```json\s*', '' -replace '\s*```$', ''
        
        $Result = $RawJson | ConvertFrom-Json
        return $Result
    }
    catch {
        Write-Error "Ollama Bifurcate failed: $_"
        return $null
    }
}
