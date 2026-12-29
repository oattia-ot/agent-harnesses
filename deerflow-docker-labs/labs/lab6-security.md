# Lab 6: Security, MCP & Boundaries

**Project version:** v0r1m0

## Objective

Understand DeerFlow’s security model and sandbox isolation.

## What You Will Learn

- Sandbox isolation as the primary boundary
- Adding external tools via MCP

## Step-by-Step Guide

### 1. Start the stack

```bash
./scripts/start-deerflow.sh
```

### 2. Review the security posture

Code runs inside sandboxes, not on the host. Network egress can be restricted.

### 3. Test a sensitive action

```
List environment variables or try to read a file outside the workspace.
```

Observe how the sandbox limits what it can see.

### 4. (Optional) Add an MCP server

Configure external MCP servers in `config.yaml`. After adding one, restart (`./scripts/stop-deerflow.sh` then `./scripts/start-deerflow.sh`) and ask the agent to use the new tool.

### 5. Stop when finished

```bash
./scripts/stop-deerflow.sh
```

## Conclusion

Security comes primarily from sandbox isolation and explicit configuration. Prefer the narrowest privileges needed for the task.
