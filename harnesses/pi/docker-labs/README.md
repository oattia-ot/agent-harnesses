# Pi Coding Agent — Docker Compose Lab Project

**Location in the monorepo:** `harnesses/pi/docker-labs`  
**Version:** see [VERSION.md](VERSION.md)

![Pi single agent loop](../../../artifacts/pi-single-agent-loop.jpg)

This project provides a ready-to-run Docker Compose environment for the [Pi coding agent](https://pi.dev/) (`@earendil-works/pi-coding-agent`).

It includes persistent sessions, a clean workspace mount, and a series of hands-on labs that explore Pi’s core use cases: basic usage, session continuity, context management, and security guardrails.

## Prerequisites

- Docker and Docker Compose v2
- A model provider:
  - Cloud: Anthropic, OpenAI, Google, etc. (API key)
  - Local: Ollama, OMLX, vLLM, LM Studio, or any OpenAI-compatible endpoint
- (Optional) Basic familiarity with terminal agents

## Quick Start

1. Clone or unzip this project.
2. (Optional) Copy the environment template if you prefer to pre-configure:
   ```bash
   cp .env.example .env
   ```
3. Make the scripts executable and start:
   ```bash
   chmod +x scripts/*.sh
   ./scripts/start-pi.sh
   ```

The start script will **ask you** how you want to configure the model:

- **1) Cloud provider** — Prompts for Anthropic / OpenAI / etc. and writes the API key into `.env`.
- **2) Local model** — Prompts for Ollama, OMLX, or any OpenAI-compatible endpoint. It automatically creates `models.json` and `settings.json` inside the persistent volume so Pi can see the local model.
- **3) Skip** — Starts with whatever is already configured.

Inside the container, your host `./workspace` directory appears as `/workspace`. All file changes persist on the host. Sessions, settings, and installed extensions live in the named volume `pi-agent-home`.

### Manual Provider Examples

If you prefer to configure without the interactive script:

**Anthropic:**
```env
ANTHROPIC_API_KEY=sk-ant-...
```

**Ollama** (create `models.json` in the volume or let the script do it):
```json
{
  "providers": {
    "ollama": {
      "baseUrl": "http://host.docker.internal:11434/v1",
      "api": "openai-completions",
      "apiKey": "ollama",
      "models": [{ "id": "llama3.2:3b" }]
    }
  }
}
```

**OMLX:**
```json
{
  "providers": {
    "omlx": {
      "baseUrl": "http://host.docker.internal:8383/v1",
      "api": "openai-completions",
      "apiKey": "local",
      "models": [{ "id": "gemma-4-31B-it-oQ4e-mtp" }]
    }
  }
}
```

After starting Pi you can switch models with `/model` or authenticate additional providers with `/login`.

## Project Layout

```
.
├── Dockerfile              # Official-style Pi image
├── docker-compose.yml      # Compose definition with persistent volume
├── .env.example            # Environment template
├── configs/
│   └── pi-safeguard.json   # Example safeguard configuration
├── scripts/
│   ├── start-pi.sh         # Interactive start helper
│   └── resume-pi.sh        # Resume latest session
├── workspace/              # Your project files (mounted into the container)
└── labs/                   # Step-by-step lab tutorials
```

## Labs

Each lab is a self-contained tutorial with objectives, detailed steps, and a conclusion summarizing what you learned.

| Lab | Topic | File |
|-----|-------|------|
| 1 | Basic deployment & first conversation | [labs/lab1-basic-deployment.md](labs/lab1-basic-deployment.md) |
| 2 | Persistent sessions & resuming | [labs/lab2-persistent-sessions.md](labs/lab2-persistent-sessions.md) |
| 3 | Context compaction & long conversations | [labs/lab3-context-compaction.md](labs/lab3-context-compaction.md) |
| 4 | Security guardrails with pi-safeguard | [labs/lab4-guardrails.md](labs/lab4-guardrails.md) |
| 5 | Editing previous responses | [labs/lab5-session-editing.md](labs/lab5-session-editing.md) |
| 6 | Project trust & security boundaries | [labs/lab6-project-trust.md](labs/lab6-project-trust.md) |

## Notes on Security

Pi has minimal built-in content safety. The recommended way to run it is inside a container or sandbox (as this project does). Additional guardrails such as `pi-safeguard` can be installed at runtime (see Lab 4).

Never mount your host `~/.pi` directory into the container unless you intentionally want the container to access your host credentials and sessions.

## Stopping & Cleaning Up

```bash
docker compose down          # Stop containers
docker volume rm pi-docker-labs_pi-agent-home   # Remove persistent data (careful!)
```

Enjoy exploring Pi!
