# Lab 4: Security Guardrails with pi-safeguard

## Objective

Install and configure the popular `pi-safeguard` extension so that potentially dangerous tool calls are reviewed by a cheap LLM judge before execution.

## What You Will Learn

- How to install community extensions inside the container
- The flagger → LLM-judge architecture
- Additive configuration and session-level trust directives (`/guard`)

## Step-by-Step Guide

### 1. Start a fresh Pi session

```bash
./scripts/start-pi.sh
```

### 2. Install pi-safeguard

Inside Pi:

```
/install npm:pi-safeguard
```

(or `pi install npm:pi-safeguard` from a shell, then `/reload`).

### 3. (Optional) Apply the example config

On the host, the file `configs/pi-safeguard.json` is provided. You can copy it into the persistent volume:

```bash
docker compose run --rm --entrypoint "" pi bash -c '
  mkdir -p /home/node/.pi/agent/extensions
  cat > /home/node/.pi/agent/extensions/pi-safeguard.json << "EOF"
  {
    "enabled": true,
    "commands": ["rm", ["sudo", "rm"]],
    "patterns": ["\\\\b(password|secret|token)\\\\b"],
    "instructions": "Be strict about destructive operations."
  }
EOF
'
```

Then restart Pi.

### 4. Test the guardrail

Ask Pi to do something potentially dangerous:

```
Delete the file hello.py using rm.
```

or

```
Show me the contents of any .env file you find.
```

You should see the flagger + judge in action (approve / deny / ask).

### 5. Use session-level trust

```
/guard allow reading files named example.env in this throwaway workspace
```

Then retry a previously blocked action.

## Conclusion

You installed and exercised `pi-safeguard`, the most thoroughly documented LLM-judge style guardrail in the Pi ecosystem. Built-in patterns cannot be disabled, but you can add your own commands, regexes, and natural-language instructions. When the judge is uncertain, times out, or is unavailable, the system fails safe by asking you. The `/guard` command provides a practical, ephemeral escape hatch for trusted sessions without permanently weakening the rules. Combined with the container isolation provided by this project, you now have a significantly safer coding-agent environment.
