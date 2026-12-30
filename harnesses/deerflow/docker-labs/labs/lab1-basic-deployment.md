# Lab 1: Basic Deployment & First Conversation

**Project version:** v0r1m0

## Objective

Deploy DeerFlow with Docker Compose and complete a simple interactive session in the web UI.

## What You Will Learn

- How to start and stop the official DeerFlow Docker stack
- How the web UI works
- Basic agent interaction

## Prerequisites

- Docker Compose v2.24+
- Either a cloud API key or a running local model server

## Step-by-Step Guide

### 1. Start the environment

```bash
chmod +x scripts/*.sh
./scripts/start-deerflow.sh
```

Follow the prompts (choose cloud or local model, including OMLX).  
Optionally set an admin account when asked (credentials are stored in `.env`).

### 2. Open the web UI

Open the URL printed by the script (usually http://localhost:2026 or the port you chose).  
If you skipped admin creation, visit `/setup` to create the first admin.

### 3. Have a first conversation

```
Create a file called hello.py that prints "Hello from DeerFlow".
```

### 4. Check outputs

Generated files appear in the agent’s workspace or the outputs panel in the UI.

### 5. Stop when finished

```bash
./scripts/stop-deerflow.sh
```

## Conclusion

You deployed DeerFlow as a multi-service Docker stack. Sessions, memory, and sandbox state persist across restarts when volumes are preserved.
