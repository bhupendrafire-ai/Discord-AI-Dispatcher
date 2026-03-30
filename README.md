# Discord AI Dispatcher

A high-precision, local-AI-driven notification engine for Discord. This repository provides a "Zero-Leak" architecture that combines hard heuristics with LLM reasoning (via Ollama) to ensure 100% routing accuracy for machine, project, and quality updates.

---

## 🚀 Key Features

- **Hybrid Routing Engine**: Combines prioritized regex-based "Hard Overrides" with AI-driven fallback categorization. No more project updates flooding your machine channels.
- **AI Bifurcation**: Uses local LLMs to intelligently classify raw JSON events into distinct business categories (VMC, QUALITY, PROJECT, EMPLOYEE).
- **High-Density Aesthetics**: Enforces mandatory bolding, specific label list adherence, and horizontal dividers for professional Discord readability.
- **Local-First Architecture**: Runs entirely on your local infrastructure (e.g., DeepSeek on Ollama), ensuring data privacy and zero API costs.

---

## 🛠️ Components

### 1. The Core Library (`/lib/`)
- `Invoke-OllamaBifurcate`: Requests a JSON-structured categorization and formatted message from the AI.
- `Invoke-OllamaFormat`: Direct formatting function for cases where the category is already known (Hard Overrides).
- `Send-DiscordWebhook`: Robust delivery to Discord endpoints.

### 2. Hybrid Routing Logic (The "Zero-Leak" Pattern)
Small local models can sometimes be biased by specific keywords (like machine names). This engine uses a **Two-Tier Routing** approach:

1.  **Tier 1 (Hard Override)**: Direct check for high-certainty keywords (e.g., `Designing`, `General Update`) or valid machine IDs (e.g., `H1`, `K1`).
2.  **Tier 2 (AI Bifurcation)**: If no hard match is found, the payload is passed to the AI for advanced reasoning.

---

## 📝 Setup Instructions

### Prerequisites
- **Ollama**: Installed and running locally (`http://127.0.0.1:11434`).
- **Model**: Recommended: `mannix/deepseek-coder-v2-lite-instruct:iq3_xs` or higher.
- **PowerShell**: 5.1+ or Core.

### Integration Steps
1.  **Configure Webhooks**: Set up your Discord Webhooks in a JSON mapping.
2.  **Define Rules**: Identify your "Hard Override" keywords and valid machine names.
3.  **Deploy Pollers**: Use the provided examples to ingest data from your internal APIs or MongoDB streams.

---

## 🎨 Aesthetic Standards

The AI instructions in this library enforce strict professional aesthetics:
- **Mandatory Bolding**: Labels MUST be wrapped in `**` (e.g., **Part Name**: Value).
- **No VMC Labels for Projects**: Dynamically stripping machine-specific fields from project-bound updates.
- **Visual Separation**: Every notification concludes with a `---` horizontal divider to separate sequential updates on mobile devices.

---

## 📖 Example Usage

```powershell
# Load the library
. "./lib/Invoke-OllamaFormat.ps1"

# Hard Override check
if ($alert.statusDetails -match "Designing|Project") {
    $Category = "PROJECT"
    $Message = Invoke-OllamaFormat -JsonContent $Payload -PromptTemplate $ProjectPrompt
} else {
    $Bifurcation = Invoke-OllamaBifurcate -JsonContent $Payload -PromptTemplate $GeneralPrompt
    $Category = $Bifurcation.category
    $Message = $Bifurcation.message
}
```

---

*Designed for high-precision manufacturing and engineering notification pipelines.*
