# Version History

**Current version:** v0r1m0

## Changelog

### v0r1m0 (2026-12-29)

- Initial release of the DeerFlow Docker Labs project (converted from the Pi coding-agent labs).
- Interactive start script (`scripts/start-deerflow.sh`):
  - Clones the official DeerFlow repo (or detects an incomplete checkout)
  - Handles GitHub access failures with alternatives
  - Model configuration: cloud providers, Ollama, OMLX, and generic OpenAI-compatible endpoints
  - Automatically writes the model entry into `config.yaml`
  - Port conflict detection (default 2026) with option to choose another port
  - Optional admin account creation via `.env` (`ADMIN_EMAIL` / `ADMIN_PASSWORD`)
- Stop script (`scripts/stop-deerflow.sh`).
- Six hands-on labs covering deployment, memory, sandbox, skills, subagents, and security.
- Example model configurations (`configs/model-examples.yaml`) including OMLX.
- Ready-to-use `.env` with demo admin credentials.
- Menu prompts re-ask until a valid option is entered.
- Model `api_key` is always written as a quoted string.

## Notes

- Version format: `v{major}r{revision}m{minor}`
- DeerFlow itself does not auto-create the admin from environment variables. The start script calls the official initialize API after the stack is healthy when credentials are present.
- This lab lives under `harnesses/deerflow/docker-labs` in the agent-harnesses monorepo.
