# Version History

**Current version:** v0r1m1

## Changelog

### v0r1m1 (2026-12-30)

- Menu choices in `start-pi.sh` are validated. Invalid input re-prompts until a valid option is entered.

### v0r1m0 (2026-12-29)

- Initial release of the Pi Coding Agent Docker Compose lab.
- Docker Compose + Dockerfile wrapping the official Pi coding agent.
- Interactive start script (`scripts/start-pi.sh`) with model-platform selection:
  - Cloud providers (Anthropic, OpenAI, Google, etc.)
  - Local endpoints (Ollama, OMLX, or any OpenAI-compatible server)
- Hands-on labs for getting started, tools, and multi-agent workflows.
- Example configurations and a sample workspace.
- Environment template (`.env.example`) with provider and model settings.

## Notes

- Version format: `v{major}r{revision}m{minor}`
- This lab lives under `harnesses/pi/docker-labs` in the agent-harnesses monorepo.
