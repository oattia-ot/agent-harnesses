# DeerFlow SuperAgent — Docker Compose Lab Project

**Location in the monorepo:** `harnesses/deerflow/docker-labs`  
**Version:** v0r1m0  
See [VERSION.md](VERSION.md) for the full changelog.

![DeerFlow lead agent and sub-agents](../../../artifacts/deerflow-lead-and-subagents.jpg)

This project provides a guided, hands-on lab environment for [DeerFlow](https://github.com/bytedance/deer-flow) — ByteDance’s open-source **SuperAgent harness**.

Unlike a simple terminal coding agent, DeerFlow is a full multi-service system (web UI + gateway + sandboxes + memory + skills + subagents) built on LangGraph. This lab project wraps the official Docker workflow with interactive setup helpers and step-by-step labs.

## Overview

**DeerFlow** (Deep Exploration and Efficient Research Flow) is an open-source "SuperAgent harness" and multi-agent research framework created by ByteDance under the MIT license. Built on LangGraph, it coordinates sub-agents, sandboxes, persistent memory, and tools to run deep web research, write and execute code, and produce deliverables like reports, slides, and audio.

- Official site: [https://deerflow.tech/](https://deerflow.tech/)
- GitHub: [https://github.com/bytedance/deer-flow](https://github.com/bytedance/deer-flow)
- Background: [DEV.to overview](https://dev.to/arshtechpro/deerflow-20-what-it-is-how-it-works-and-why-developers-should-pay-attention-3ip3)

### Is it free?

Yes—the software itself is free and open-source under the MIT license. Your main costs are compute/hardware (for local or containerized sandboxes) and any API/token fees if you connect paid cloud models or search providers instead of local ones.

### What it does

- **Agent orchestration (v2 rewrite):** DeerFlow 2.0 is a ground-up rewrite (separate from the original `1.x` research branch) using a lead agent loop with context compaction, memory, and parallel sub-agent delegation.
- **Progressive skills:** Loads Markdown-based skills (`SKILL.md`) on demand rather than dumping every instruction into context upfront.
- **Sandboxed execution:** Runs shell commands, Python scripts, and file workflows inside isolated environments (local, Docker, Kubernetes, or cloud backends), typically separating uploads, workspace, and outputs.
- **Search, MCP, and knowledge bases:** Connects to web search/crawling tools, MCP tools, and external/private knowledge bases.
- **Model flexibility:** Works with cloud APIs (such as OpenAI, Anthropic, Gemini, DeepSeek, or Doubao) as well as local models via Ollama, OMLX, vLLM, LM Studio, and other OpenAI-compatible endpoints.
- **Triggers and outputs:** Accessible through a web workspace, APIs/schedules, and chat integrations (like Slack, Telegram, or Lark), generating research reports, charts, slides, web pages, or podcasts depending on configuration.

### Quick start & trade-offs

You can inspect the setup instructions on the [ByteDance DeerFlow GitHub repository](https://github.com/bytedance/deer-flow) or browse demos on the [DeerFlow official site](https://deerflow.tech/). Note that default local execution is less isolated than Docker or Kubernetes sandboxes, so container hardening and credential review matter before running untrusted tasks.

This lab project wraps the official Docker workflow so you get the safer containerized path by default.

## Prerequisites

- Docker and Docker Compose **v2.24+** (`docker compose version`)
- Git (or a pre-downloaded source tree if GitHub is blocked)
- Make
- A model provider:
  - Cloud: OpenAI, Anthropic, Google, DeepSeek, Doubao, etc. (API key)
  - Local: Ollama, OMLX, vLLM, LM Studio, or any OpenAI-compatible endpoint
- Recommended resources for Docker mode: 4+ vCPU, 8+ GB RAM

## Quick Start

1. Unzip this project.
2. Make the scripts executable and start:

   ```bash
   chmod +x scripts/*.sh
   ./scripts/start-deerflow.sh
   ```

The start script will:

- Detect an incomplete checkout and offer alternatives if GitHub is blocked
- Guide you through model configuration (cloud, Ollama, **OMLX**, or other local)
- Write the model into `config.yaml`
- Check for port conflicts (default 2026) and let you choose another
- Create the first admin account automatically on startup from `.env` (defaults: `admin@deerflow.demo` / `DeerFlowLab1!`). Set `SKIP_ADMIN=1` to skip.
- Run `make docker-init` and `make docker-start`

Once ready, open the URL the script prints (usually **http://localhost:2026**).

### Admin account

DeerFlow does **not** create the first admin automatically from environment variables.  
The start script can still manage credentials in `.env` and call the initialize API for you:

- If `ADMIN_EMAIL` and `ADMIN_PASSWORD` are already in `.env`, they are used.
- Otherwise the script asks whether you want to set them now.
- After the stack is up it POSTs to `/api/v1/auth/initialize` (only works when no admin exists).
- Password must be at least 8 characters.

You can also skip this and create the admin later in the browser at `/setup`.

Example `.env` entries (a ready-to-use `.env` is included in this package):

```env
ADMIN_EMAIL=admin@deerflow.demo
ADMIN_PASSWORD=DeerFlowLab1!
```

**Password rules:** minimum 8 characters and must **not** be in DeerFlow’s common-password blocklist.  
`Passw0rd`, `password123`, `admin123`, etc. are rejected. Change the demo password before using this beyond localhost.

### If GitHub is blocked

The script will ask you to either:

- Point at an existing full DeerFlow checkout (must contain a `Makefile`), or
- Extract a source tarball into `./deer-flow/` and re-run.

## Stopping

```bash
./scripts/stop-deerflow.sh
```

This runs `make docker-stop` inside the DeerFlow directory (falls back to `docker compose down` if needed). Data volumes are preserved.

## Project Layout

```
.
├── VERSION.md                # Changelog (current: v0r1m0)
├── README.md
├── scripts/
│   ├── start-deerflow.sh     # Interactive clone / config / start helper
│   └── stop-deerflow.sh      # Stop the Docker stack
├── configs/
│   └── model-examples.yaml   # Example model snippets (incl. OMLX)
├── workspace/                # Sample files
└── labs/                     # Step-by-step lab tutorials
```

## Labs

| Lab | Topic | File |
|-----|-------|------|
| 1 | Basic deployment & first conversation | [labs/lab1-basic-deployment.md](labs/lab1-basic-deployment.md) |
| 2 | Persistent memory & sessions | [labs/lab2-persistent-memory.md](labs/lab2-persistent-memory.md) |
| 3 | Sandbox code execution | [labs/lab3-sandbox-execution.md](labs/lab3-sandbox-execution.md) |
| 4 | Skills (SKILL.md) | [labs/lab4-skills.md](labs/lab4-skills.md) |
| 5 | Subagents & long-horizon tasks | [labs/lab5-subagents.md](labs/lab5-subagents.md) |
| 6 | Security, MCP & boundaries | [labs/lab6-security.md](labs/lab6-security.md) |

## Notes on Security

DeerFlow runs agents with tool access inside isolated sandboxes. Prefer the containerized setup this project uses. Never commit real API keys.

Enjoy exploring DeerFlow!
