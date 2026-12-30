# Lab 1: Basic Deployment & First Connection

## Objective

Deploy n8n and the n8n-mcp server with Docker Compose and verify both services are healthy.

## What You Will Learn

- How to start the combined stack
- How to generate required secrets
- How to confirm the MCP health endpoint

## Prerequisites

- Docker Compose is installed
- The project is unzipped and you are in the project root

## Step-by-Step Guide

### 1. Prepare the environment

```bash
cp .env.example .env
chmod +x scripts/start-n8n-mcp.sh
./scripts/start-n8n-mcp.sh
```

The script generates `AUTH_TOKEN` and `N8N_ENCRYPTION_KEY` if they are missing and starts the containers.

### 2. Wait for healthy services

```bash
docker compose ps
```

Both `n8n` and `n8n-mcp` should show as healthy after a short time.

### 3. Check the MCP health endpoint

Replace `YOUR_AUTH_TOKEN` with the value from your `.env`:

```bash
curl -H "Authorization: Bearer YOUR_AUTH_TOKEN" http://localhost:3000/health
```

You should receive a JSON success response.

### 4. Open the n8n UI and complete setup

Visit http://localhost:5678.

On the first-run wizard use the owner credentials from `.env` (change them in `.env` if needed):

- **Email:** value of `ADMIN_EMAIL` (default `admin@n8n.demo`)
- **Password:** value of `ADMIN_PASSWORD` (default `N8NLab1!`)

Finish the wizard to create the account.

### 5. (Optional) Create an API key

1. Go to **Settings → API**.
2. Click **Create API Key**, copy the key.
3. Add `N8N_API_KEY=...` to `.env` and run `docker compose restart n8n-mcp`.

### 6. Stop the stack when finished

```bash
./scripts/stop-n8n-mcp.sh
```

## Conclusion

You now have a running n8n instance and a companion MCP server. In the next lab you will generate an API key and connect an AI client.
