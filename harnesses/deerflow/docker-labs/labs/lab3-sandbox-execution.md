# Lab 3: Sandbox Code Execution

**Project version:** v0r1m0

## Objective

Experience isolated code execution inside DeerFlow’s Docker sandboxes.

## What You Will Learn

- How the agent runs shell and Python in a sandbox
- Persistent filesystem inside a sandbox

## Step-by-Step Guide

### 1. Start the stack

```bash
./scripts/start-deerflow.sh
```

### 2. Ask the agent to write and run code

```
Create a Python script that generates a Fibonacci sequence up to 20 numbers, save it as fib.py, run it, and show me the output.
```

### 3. Iterate

```
Add a function that checks if a number is prime and test it with the Fibonacci results.
```

The sandbox filesystem persists within the thread so the agent can iterate on the same files.

### 4. Stop when finished

```bash
./scripts/stop-deerflow.sh
```

## Conclusion

Sandboxes give DeerFlow a real computer (shell, filesystem, package installs) isolated from your host.
