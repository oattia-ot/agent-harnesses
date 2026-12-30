# Lab 3: Building a Simple Workflow with AI

## Objective

Use an AI assistant (via the MCP server) to create a basic n8n workflow.

## What You Will Learn

- How to prompt an AI to design a workflow
- How the MCP tools create and update workflows in n8n
- How to activate and test the workflow

## Prerequisites

- Labs 1 and 2 completed (API key configured, MCP client connected)

## Step-by-Step Guide

### 1. Prompt your AI assistant

Example prompt:

```
Create a simple n8n workflow that:
1. Triggers on a webhook
2. Responds with a JSON message "Hello from AI-built workflow"
3. Activate the workflow
```

### 2. Observe the result

- The AI should call the appropriate `n8n_*` tools.
- Open the n8n UI and confirm the new workflow appears.

### 3. Test the webhook

Copy the webhook URL from the n8n UI and send a request:

```bash
curl -X POST http://localhost:5678/webhook/your-webhook-path
```

### 4. Iterate

Ask the AI to add a node, change the response, or add error handling.

## Conclusion

You have experienced AI-assisted workflow creation. The same approach works for more complex automations.
