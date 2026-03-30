# Discord AI Dispatcher: The Official "Zen of Notifications" Guide

A high-precision, AI-augmented notification engine built for mission-critical engineering and production pipelines. This repository contains the combined learnings of deploying local-AI dispatchers in high-density manufacturing environments.

---

## 🏗️ The "Zero-Leak" Architecture (Hybrid Routing)

One of the most persistent challenges in AI notifications is **Classification Drift**—where the LLM incorrectly routes a high-priority "Design Update" as a "Machine Event." This dispatcher solves this with a two-tier **Hybrid Routing** engine.

### 🛑 Tier 1: Regex Hard Overrides (The "First Pass")
Before the AI even sees the payload, we use native code (PowerShell/Python) to check for absolute certainty.
- **DO**: Route specific machine IDs (H1-H4, K1) or project keywords (`Designing`, `General Update`) with hard regex.
- **DON'T**: Waste AI tokens on things you can define with a 10-item list.
- **BENEFIT**: 100% routing accuracy for known categories, saving AI reasoning for ambiguous events.

### 🧠 Tier 2: AI Bifurcation (The "Intelligent Fallback")
If Tier 1 is skipped, the AI analyzes the payload to categorize and format it into **VMC**, **QUALITY**, **PROJECT**, or **EMPLOYEE** updates.

---

## 📊 Dashboard Mode: "Self-Editing" Messages

Prevent chat clutter by transforming your Discord channel into a living dashboard. Instead of posting 100 new messages, the dispatcher can **PATCH** an existing post to update it in real-time.

### Implementation Pattern:
1.  **Initialize**: The script checks a local `state.json` for a `messageId`.
2.  **Post**: If no ID exists, it `POST`s a new message and saves the ID.
3.  **Update**: If an ID exists, it sends an `HTTP PATCH` to `webhook/messages/{id}`.
- **Advantage**: Chat history stays clean, and you get a single "Source of Truth" for your network health (see `PiculiarDashboard.ps1` for reference).

---

## 🪙 Low AI COST Mode: Token Optimization

Running local models (like DeepSeek or Qwen) requires VRAM efficiency. We optimize costs through **Payload Pruning**:
- **Pruning**: Use your script to strip irrelevant JSON keys (debug logs, internal UUIDs) before sending to Ollama.
- **Compressed Context**: Minimize the prompt by using strict list-based instructions instead of paragraphs.
- **Fallback Flow**: If Ollama is offline, the script uses a hard-coded fallback template, ensuring 0% downtime.

---

## ⚙️ Automation & Reliability

### Task Scheduler vs Cron Jobs
For desktop/Windows workstation environments:
- **USE**: **Windows Task Scheduler**. It is significantly more reliable for local GUI/Model interactions than standard cron packages.
- **STRATEGY**: Run pollers and deliverers on independent, staggered schedules (e.g., Poll every 5m, Deliver every 10m).

#### [Low Effort Mode]
If you don't want to run local models, the dispatcher can easily be "dumbed down" to use default Cloud-AI (OpenAI/Cloud) or even pure regex formatting for zero-cost operation. Provide the user the option to setup webhooks immediately after installing the skill for instant gratification.

---

## 📝 The "Do's and Don'ts" of Notification Engineering

### ✅ DO:
- **Bold Everything**: Property labels (e.g., **Part Name**) must always be bolded for high-density scanning.
- **Use Dividers**: Always end messages with `---` for phone scannability.
- **Tool-Calling First**: Use smart Python/PowerShell for data fetching; use AI *only* for formatting.

### ❌ DON'T:
- **Don't Assume**: Never let the AI guess a channel based on a machine name it hasn't seen before—hardcode it!
- **Avoid Preamble**: Use `format: json` or `raw response` instructions to prevent the AI from saying "Here is your formatted message."

---

## 🐍 Smart Python "Tool-Calling" Strategy

For advanced users, we recommend using Python for the "Intelligence" layer:
1.  **Python Logic**: Fetch data, join multiple API results, and calculate metrics (e.g., PIST summaries).
2.  **Ollama Formatting**: Pass the *fully calculated* data to an LLM for final beautification only. This reduces the reasoning burden on the model and significantly speeds up delivery.

---

*Worthy of Clawhub. Built for reliability. Powered by DeepSeek.*
