# Lab 5: Subagents & Long-Horizon Tasks

**Project version:** v0r1m0

## Objective

See how the lead agent decomposes work and spawns subagents.

## What You Will Learn

- Lead agent planning
- Subagent spawning
- Long-horizon research + code workflows

## Step-by-Step Guide

### 1. Start the stack

```bash
./scripts/start-deerflow.sh
```

### 2. Give a multi-part task

```
Research three popular open-source AI coding agents, compare their sandbox approaches, then generate a simple Python script that demonstrates a basic agent loop. Use subagents if helpful.
```

### 3. Observe

Watch the UI for planning steps, subagent cards, and intermediate artifacts.

### 4. Iterate

```
Improve the comparison and add a section on security considerations.
```

### 5. Stop when finished

```bash
./scripts/stop-deerflow.sh
```

## Conclusion

DeerFlow’s lead-agent + subagents + sandboxes design supports tasks that take minutes to hours.
