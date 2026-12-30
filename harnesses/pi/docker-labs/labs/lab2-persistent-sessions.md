# Lab 2: Persistent Sessions & Resuming

## Objective

Understand how Pi stores conversation history and how to resume previous sessions across container restarts.

## What You Will Learn

- Session storage location and tree structure
- Continuing the latest session with `-c`
- Starting a fresh session vs. resuming

## Step-by-Step Guide

### 1. Start a session and create history

```bash
./scripts/start-pi.sh
```

Inside Pi, have a short conversation:

```
Create a file called session-test.md and write "First session message".
```

Then exit the session.

### 2. Restart the container and resume

```bash
./scripts/resume-pi.sh
# or
docker compose run --rm -it pi -c
```

Ask:

```
What file did we just create and what does it contain?
```

Pi should remember the previous turn.

### 3. Inspect the session store (optional)

From the host:

```bash
docker volume inspect pi-docker-labs_pi-agent-home
# Or explore inside a temporary container
docker run --rm -it -v pi-docker-labs_pi-agent-home:/data alpine ls -la /data/sessions
```

Sessions live as JSONL files organized by working directory.

### 4. Start a completely new session

```bash
docker compose run --rm -it pi
# Inside: /new
```

Confirm that previous context is no longer present.

## Conclusion

You learned that Pi automatically persists every conversation as a tree of JSONL entries under `~/.pi/agent/sessions/`. Within a session the full history is reconstructed on every model request (subject to compaction). Restarting the container does not lose history because the agent home is stored in a Docker named volume. The `-c` / `--continue` flag (and the helper script) lets you pick up exactly where you left off, while `/new` starts a clean slate. This design makes long-running or multi-day coding sessions practical even when the container is ephemeral.
