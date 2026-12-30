# Version History

**Current version:** v0r1m0

## Changelog

### v0r1m0 (2026-12-30)

- Initial release of the n8n MCP Docker Compose lab.
- Docker Compose stack with n8n + n8n-mcp (`czlonkowski/n8n-mcp`).
- Interactive start script matching the model-platform style of the Pi and DeerFlow labs:
  - Cloud providers (Anthropic, OpenAI, Google, etc.)
  - Local endpoints (Ollama, OMLX, or any OpenAI-compatible server)
- Stop-all script (`scripts/stop-n8n-mcp.sh`).
- Port availability check before deployment (`N8N_PORT` and `MCP_PORT`). Suggests a free port if busy.
- Five hands-on labs covering deployment, MCP client connection, AI workflow building, debugging, and built-in n8n MCP.
- Clear instructions for generating an n8n API key after first login (n8n does not support pre-generation via env or CLI).
- `host.docker.internal` support so containers can reach local model servers on the host.
- Optional commented-out Ollama service in the compose file.
- All configurable values (ports, credentials, model settings) are driven from `.env`.

## Notes

- Version format: `v{major}r{revision}m{minor}`
- This lab lives under `integrations/n8n-mcp/docker-labs` in the agent-harnesses monorepo.
