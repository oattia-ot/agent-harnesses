# Lab 4: Debugging Failed Executions

## Objective

Use the MCP server to inspect and diagnose a failed workflow execution.

## What You Will Learn

- How to list recent executions
- How to retrieve detailed error information
- How the AI can suggest fixes

## Prerequisites

- A workflow that has failed at least once (you can intentionally break one)

## Step-by-Step Guide

### 1. Create a failing workflow

In n8n, create a workflow that deliberately fails (e.g., an HTTP request to an invalid URL) and execute it.

### 2. Ask the AI to investigate

Example prompt:

```
List my recent failed workflow executions and explain what went wrong with the latest one.
```

### 3. Review the diagnosis

The AI should use tools such as `n8n_list_executions` and `n8n_get_execution` and provide a clear explanation.

### 4. Apply a fix

Ask the AI to update the workflow with a corrected configuration and re-test.

## Conclusion

The combination of n8n-mcp and an AI assistant makes debugging workflows significantly faster.
