# n8n MCP Server — Docker Compose Lab Project

**Location in the monorepo:** `integrations/n8n-mcp/docker-labs`  
**Version:** see [VERSION.md](VERSION.md)

![n8n-mcp architecture](../../../artifacts/n8n-mcp-architecture.jpg)

This project provides a ready-to-run Docker Compose environment for **n8n** (workflow automation) together with the popular open-source **n8n-mcp** server (`czlonkowski/n8n-mcp`).

It lets AI assistants (Claude, Cursor, ChatGPT, local models via compatible clients, etc.) connect via the Model Context Protocol to build, edit, validate, test, and debug n8n workflows.

The interactive start script follows the same model-platform style as the Pi and DeerFlow labs in this repository: you can choose a cloud provider or a local endpoint (Ollama, OMLX, or any OpenAI-compatible server).

## MCP client configs

Ready-to-copy examples are in `configs/`:

- `configs/pi-mcp.json` — Pi
- `configs/deerflow-mcp.yaml` — DeerFlow
- `configs/claude-desktop-mcp.json` — Claude Desktop

Replace `YOUR_AUTH_TOKEN` with the `AUTH_TOKEN` from `.env`. See [Lab 2](labs/lab2-mcp-client.md) for details.

- Docker and Docker Compose v2
- (Optional) An MCP client such as Claude Desktop, Cursor, or any client that supports HTTP MCP endpoints
- (Optional) A local model server (Ollama, OMLX, vLLM, LM Studio, etc.) if you want to use local LLMs inside n8n workflows

## Quick Start

1. Clone or unzip this project.
2. Copy the environment template:
   ```bash
   cp .env.example .env
   ```
3. Make the start script executable and run it:
   ```bash
   chmod +x scripts/start-n8n-mcp.sh
   ./scripts/start-n8n-mcp.sh
   ```

The start script will:
- Ensure `.env` exists
- Generate missing `AUTH_TOKEN` and `N8N_ENCRYPTION_KEY`
- Ask how you want to configure the model (cloud or local: Ollama / OMLX / other)
- Save the chosen settings to `.env`
- Start the stack
- Print the URLs and the steps to generate an n8n API key

### Access points

| Service     | URL                          | Notes                                      |
|-------------|------------------------------|--------------------------------------------|
| n8n UI      | http://localhost:5678        | Create your account on first visit         |
| n8n-mcp     | http://localhost:3000/health | Health check (requires Bearer AUTH_TOKEN)  |
| MCP endpoint| http://localhost:3000/mcp    | Use with MCP clients                       |

## Step-by-step n8n setup

After the start script finishes and the containers are healthy:

1. Open your browser and go to **http://localhost:5678**.
2. On the first-run setup wizard, create the owner account using the credentials from `.env` (you can change them there if needed):
   - **Email:** value of `ADMIN_EMAIL` (default `admin@n8n.demo`)
   - **Password:** value of `ADMIN_PASSWORD` (default `N8NLab1!`)
   - Fill in a first name / last name of your choice and finish the wizard.
3. You are now logged in to n8n.
4. (Recommended) Generate an API key for the MCP server:
   - Go to **Settings → API** (or **Instance settings → n8n API**).
   - Click **Create API Key**, give it a label (e.g. `mcp-lab`), and copy the key.
   - Add it to `.env`:
     ```
     N8N_API_KEY=your-copied-key
     ```
   - Restart the MCP container:
     ```bash
     docker compose restart n8n-mcp
     ```
5. (Optional) Enable **Instance-level MCP** under Settings if you want to use n8n’s built-in MCP features, and copy the token into `N8N_MCP_ACCESS_TOKEN`.

### Generating a temporary n8n API key

n8n does **not** support pre-generating an API key via an environment variable or a simple CLI command. You must create it in the UI after the first login (see step 4 above).

The key is required for the full set of `n8n_*` management tools (create/update workflows, list executions, etc.). Without it the MCP server still works for documentation and validation tools.

## Using local models (Ollama, OMLX, etc.)

The start script saves the base URL and model name you choose into `.env`. Inside n8n:

1. Create a credential of type **Ollama** (or **OpenAI** for OpenAI-compatible endpoints such as OMLX, vLLM, or LM Studio).
2. Set the Base URL to the value saved in `.env` (e.g. `http://host.docker.internal:11434` for Ollama on the host, or `http://ollama:11434` if you uncomment the optional Ollama service in `docker-compose.yml`).
3. Attach an **Ollama Chat Model** (or OpenAI Chat Model) to an AI Agent or Basic LLM Chain node.

Containers can reach services on the host via `host.docker.internal` (the compose file already adds the required `extra_hosts` entry).

## Project Layout

```
.
├── docker-compose.yml      # n8n + n8n-mcp services
├── .env.example            # Environment template (includes model platform vars)
├── scripts/
│   ├── start-n8n-mcp.sh    # Interactive start helper (cloud / local model choice)
│   └── stop-n8n-mcp.sh     # Stop all services
├── VERSION.md              # Version and changelog
├── workspace/              # Optional shared files
└── labs/                   # Step-by-step lab tutorials
```

## Labs

| Lab | Topic                              | File                                      |
|-----|------------------------------------|-------------------------------------------|
| 1   | Basic deployment & first connection| [labs/lab1-basic-deployment.md](labs/lab1-basic-deployment.md) |
| 2   | Connecting an MCP client           | [labs/lab2-mcp-client.md](labs/lab2-mcp-client.md) |
| 3   | Building a simple workflow with AI | [labs/lab3-build-workflow.md](labs/lab3-build-workflow.md) |
| 4   | Debugging failed executions        | [labs/lab4-debugging.md](labs/lab4-debugging.md) |
| 5   | Using n8n’s built-in MCP           | [labs/lab5-builtin-mcp.md](labs/lab5-builtin-mcp.md) |

## Connecting an MCP Client

Example for Claude Desktop / Cursor (using `mcp-remote`):

```json
{
  "mcpServers": {
    "n8n-mcp": {
      "command": "npx",
      "args": [
        "-y",
        "mcp-remote",
        "http://localhost:3000/mcp",
        "--header",
        "Authorization: Bearer YOUR_AUTH_TOKEN"
      ]
    }
  }
}
```

Any MCP client that supports HTTP endpoints can be used (including clients that themselves run local models).

## Stopping & Cleaning Up

```bash
./scripts/stop-n8n-mcp.sh
# or
docker compose down

# Optional: remove persistent data
docker volume rm n8n-mcp-docker-labs_n8n_data n8n-mcp-docker-labs_n8n-mcp-data
```

See [VERSION.md](VERSION.md) for the current version (v0r1m0) and changelog.

Enjoy exploring AI-assisted n8n workflow automation with cloud or local models!
