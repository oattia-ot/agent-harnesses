# agent-harnesses

**A growing collection of open-source agent harnesses**

This repository is a curated space for exploring, comparing, and getting started with different **agent harnesses** — the runtimes that sit between you and an AI model, giving it tools, memory, and the ability to complete real multi-step work.

### Currently included
- **Pi** — ultra-minimal terminal coding partner you can shape yourself  
- **DeerFlow** — batteries-included multi-agent “digital coworker” for long research and creation tasks  

### Coming soon
Additional harnesses will be added over time (examples under consideration include Freehand and others).  
Each will get its own getting-started guide and comparison notes so you can pick the right tool for the job.

Both **Pi** and **DeerFlow** are open-source (MIT).  
They help AI models do real work — reading files, writing code, running commands, and completing multi-step tasks.

They solve **different problems**:

- **Pi** = ultra-minimal terminal coding partner you can shape yourself  
- **DeerFlow** = batteries-included multi-agent “digital coworker” for long research and creation tasks

![Pi vs DeerFlow overview](./artifacts/pi-vs-deerflow-overview.jpg)

---

## What is an Agent Harness?

A *harness* is the runtime that sits between you and the AI model.  
It gives the model tools, manages context, and keeps the loop running until the task is done.

| | **Pi** | **DeerFlow 2.0** |
|---|---|---|
| **Philosophy** | Minimal & malleable | Batteries-included SuperAgent |
| **Best for** | Fast interactive coding, local models, custom workflows | Deep research, reports, slide decks, long autonomous workflows |
| **Interface** | Terminal (TUI) inside your project folder | Web UI (`localhost:2026`) + Slack/Telegram/Feishu + API |
| **Core tools** | Just 4: `read`, `write`, `edit`, `bash` | Rich built-in tools + progressive skills + sandboxed execution |
| **Multi-agent** | Single agent by default (add via extensions) | Lead agent + parallel sub-agents out of the box |
| **Memory** | Session tree (you can rewind) | Persistent long-term memory |
| **Sandboxing** | Direct host access (add Docker if you want) | Isolated Docker/K8s sandboxes by default |
| **Tech stack** | Pure TypeScript / Node.js | Python (LangGraph) + TypeScript frontend |
| **System prompt** | Very small (<1,000 tokens) | Larger, feature-rich |
| **Customization** | Write TypeScript extensions or ask Pi to write them | Skills (SKILL.md), config, and extensions |

---

## How to Choose

### Choose **Pi** if you want:
- A fast, lightweight coding partner in the terminal
- To keep token costs low (even with smaller local models)
- To build exactly the workflow you need (extensions, skills, packages)
- Something that stays out of your way

![Pi single agent loop](./artifacts/pi-single-agent-loop.jpg)

### Choose **DeerFlow** if you want:
- An autonomous coworker that can research a topic and deliver a finished report or slide deck
- Parallel sub-agents working inside safe sandboxes
- Web UI, chat integrations, and long-running background tasks
- Less setup for complex multi-step work (once Docker is running)

![DeerFlow lead agent and sub-agents](./artifacts/deerflow-lead-and-subagents.jpg)

> **They can work together.**  
> Some developers use DeerFlow’s Agent Client Protocol (ACP) to hand specific coding tasks to a local Pi instance.

---

## Getting Started with Pi (5 minutes)

**Requirements:** Node.js 22.19+ (installer can help) and an LLM API key or subscription.

### 1. Install

```bash
# macOS / Linux
curl -fsSL https://pi.dev/install.sh | sh

# Windows
powershell -c "irm https://pi.dev/install.ps1 | iex"

# Or with npm
npm install -g --ignore-scripts @earendil-works/pi-coding-agent
```

### 2. Start in a project

```bash
cd /path/to/your/project
pi
```

### 3. Authenticate

Inside Pi, run:

```
/login
```

Or set an environment variable before starting (example for Anthropic):

```bash
export ANTHROPIC_API_KEY=sk-ant-...
pi
```

### 4. Try your first task

```
Explain how this repository is structured.
```

```
Add a README section describing the main modules.
```

Useful commands:
- `/model` — switch model
- `/thinking` — adjust reasoning effort
- `@filename` — mention a file
- `!git status` — run a shell command and include the output

**Docs:** https://pi.dev/docs  
**GitHub:** https://github.com/earendil-works/pi

---

## Getting Started with DeerFlow (10–15 minutes)

**Requirements:** Docker (recommended), Python 3.12+, Node.js 22+, and at least one LLM API key.

### 1. Clone and configure

```bash
git clone https://github.com/bytedance/deer-flow.git
cd deer-flow
make setup          # interactive wizard → creates config.yaml + .env
```

Add your API keys to `.env` (the wizard helps).

### 2. Start with Docker (easiest)

```bash
make docker-init    # pull sandbox image (first time only)
make docker-start   # start everything
```

Open **http://localhost:2026**

### 3. Alternative: local development

```bash
make check          # verify tools
make install
make dev
```

### 4. Try a first task in the web UI

Example prompts:
- “Research the top 5 open-source coding agents in 2026 and create a short comparison table.”
- “Analyze this CSV and generate a summary report with charts.”

**Docs:** https://deerflow.tech  
**GitHub:** https://github.com/bytedance/deer-flow

---

## Quick Decision Guide

| Your goal | Start with |
|-----------|------------|
| Daily coding in the terminal, fast iteration, local models | **Pi** |
| Research → report / slides / web page, multi-agent, set-and-forget | **DeerFlow** |
| Want both | Run DeerFlow for big tasks and Pi for hands-on coding |

---

## Resources

- Pi Quickstart: https://pi.dev/docs/latest/quickstart
- DeerFlow Quick Start: https://deerflow.tech
- Both are MIT licensed and model-agnostic (OpenAI, Anthropic, DeepSeek, local models via Ollama, etc.)

---

*This README was written for juniors who want a clear starting point.  
Pick one, follow the tutorial, and experiment. You can always add the other later.  
More agent harnesses will be added to this collection over time.*
