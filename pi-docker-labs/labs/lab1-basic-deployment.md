# Lab 1: Basic Deployment & First Conversation

## Objective

Deploy the Pi coding agent with Docker Compose and complete a simple interactive coding session.

## What You Will Learn

- How to build and run Pi in an isolated container
- How workspace files are shared between host and container
- Basic Pi commands and the interactive TUI

## Prerequisites

- Docker Compose is installed
- Either a cloud API key **or** a running local model server (Ollama, OMLX, etc.)

## Step-by-Step Guide

### 1. Prepare the workspace

Create a simple project file on the host:

```bash
echo '# Hello Pi' > workspace/README.md
echo 'print("Hello from Pi")' > workspace/hello.py
```

### 2. Build the image

```bash
docker compose build
```

### 3. Start an interactive session (with setup prompt)

```bash
chmod +x scripts/start-pi.sh
./scripts/start-pi.sh
```

The script will ask:

- **1** Cloud provider → enter your API key
- **2** Local model (Ollama / OMLX / other) → enter base URL and model name (it writes `models.json` automatically)
- **3** Skip and use existing config

### 4. Verify the environment

Inside Pi, run:

```
!pwd
!ls -la
```

You should see `/workspace` and the files you created on the host.

```

### 4. Verify the environment

Inside Pi, run:

```
!pwd
!ls -la
```

You should see `/workspace` and the files you created on the host.

### 5. Have a first conversation

Ask Pi something simple:

```
Read the hello.py file and suggest an improvement.
```

Or:

```
Create a new file called notes.md with a short summary of what Pi is.
```

### 6. Exit

Type `/quit` or press `Ctrl+C` / `Ctrl+D` to leave the session.

## Conclusion

In this lab you successfully deployed Pi inside a Docker container using Docker Compose. You observed that:

- The container provides strong isolation by default.
- The host `workspace/` directory is bidirectionally mounted, so changes made by Pi appear immediately on your machine.
- Sessions and settings are stored separately in a named Docker volume, keeping your host home directory clean.
- Pi’s interactive TUI works exactly the same way inside the container as it does natively.

You now have a repeatable, isolated environment ready for the remaining labs.
