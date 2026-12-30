# Lab 5: Using n8n’s Built-in MCP

## Objective

Enable n8n’s native instance-level MCP server and (optionally) connect it to n8n-mcp.

## What You Will Learn

- How to enable Instance-level MCP in the n8n UI
- The difference between the community n8n-mcp and n8n’s built-in server
- How to pass the access token to n8n-mcp

## Prerequisites

- Stack is running and you are logged into n8n

## Step-by-Step Guide

### 1. Enable Instance-level MCP

1. In n8n go to **Settings → Instance-level MCP**
2. Toggle **Enable MCP access**
3. Copy the access token or the server URL

### 2. (Optional) Feed the token to n8n-mcp

Add the token to `.env`:

```
N8N_MCP_ACCESS_TOKEN=your-token-here
```

Then restart:

```bash
docker compose restart n8n-mcp
```

### 3. Explore additional tools

With the token present, extra tools related to n8n Agents and certain advanced operations become available.

### 4. Compare

Note that n8n’s built-in MCP is focused on exposing existing workflows as tools, while the community n8n-mcp provides rich workflow-building and debugging capabilities.

## Conclusion

You now understand both the official and community MCP options and how they can complement each other.
