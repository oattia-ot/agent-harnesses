# Lab 6: Project Trust & Security Boundaries

## Objective

Understand Pi’s project-trust mechanism and the security implications of running an agent with filesystem and process access.

## What You Will Learn

- What project trust protects
- Why containerization is the strongest practical boundary
- How to inspect and manage trust decisions

## Step-by-Step Guide

### 1. Create a project-level configuration

On the host:

```bash
mkdir -p workspace/.pi
echo '{ "theme": "dark" }' > workspace/.pi/settings.json
```

### 2. Start Pi in that directory

```bash
./scripts/start-pi.sh
```

The first time Pi sees `.pi/settings.json` (or extensions, skills, etc.) it will ask you to trust the project.

### 3. Deny trust and observe the difference

Restart and choose not to trust. Notice that project-level settings and extensions are not loaded.

### 4. Review the security model

Read the official guidance (available inside the container or online):

- Pi does not ask for approval before every tool call.
- Safety comes from limiting what the process can access.
- Running inside this Docker container is the recommended strong boundary.

### 5. Experiment with a read-only mount (optional advanced)

You can modify `docker-compose.yml` to mount the workspace read-only:

```yaml
volumes:
  - ./workspace:/workspace:ro
```

Rebuild and observe that Pi can still read but cannot write files.

## Conclusion

You learned that project trust is a startup control that prevents untrusted folders from silently loading executable extensions or settings. It is **not** a runtime sandbox. The real protection comes from the container boundary you are already using: the agent can only see the directories and environment variables you explicitly expose. Combined with optional guardrail extensions (Lab 4), this gives you a practical, layered security model for daily coding-agent work. Always prefer the narrowest mount and the least privilege necessary for the task at hand.
