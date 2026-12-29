# Lab 2: Persistent Memory & Sessions

**Project version:** v0r1m0

## Objective

Understand how DeerFlow keeps long-term memory and conversation state.

## What You Will Learn

- Thread-isolated memory
- How preferences persist across restarts

## Step-by-Step Guide

### 1. Start the stack

```bash
./scripts/start-deerflow.sh
```

### 2. Create memory

In the web UI tell the agent:

```
Remember that my favorite programming language is Python and that I prefer detailed comments.
```

### 3. Restart the stack

```bash
./scripts/stop-deerflow.sh
./scripts/start-deerflow.sh
```

### 4. Verify

Open the UI again and ask:

```
What programming language do I prefer? Write a short example with good comments.
```

The agent should recall the preference.

## Conclusion

DeerFlow’s memory system and persistent volumes make multi-session work practical. Use the stop/start scripts to cleanly restart without losing data.
