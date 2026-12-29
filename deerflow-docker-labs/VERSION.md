# Version History

Current version: **v0r1m0**

Version scheme: `v{major}r{minor}m{patch}`  
- **major** — breaking changes to the lab project structure or workflow  
- **minor** — new features (scripts, labs, integrations)  
- **patch** — bug fixes, docs, small improvements  

---

## v0r1m0 — 2026-12-29

Initial release of the DeerFlow Docker Labs project (converted from the Pi coding-agent labs).

### Added
- Interactive start script (`scripts/start-deerflow.sh`)
  - Clones official DeerFlow repo (or detects incomplete checkout)
  - Handles GitHub access failures with alternatives (point to existing checkout, extract tarball)
  - Model configuration: cloud providers, Ollama, **OMLX**, and generic OpenAI-compatible endpoints
  - Automatically writes model entry into `config.yaml` (replaces previous lab-added block)
  - Port conflict detection (default 2026) with option to choose another port
  - Optional admin account creation via `.env` (`ADMIN_EMAIL` / `ADMIN_PASSWORD`) and `POST /api/v1/auth/initialize`
- Stop script (`scripts/stop-deerflow.sh`)
- Six hands-on labs covering deployment, memory, sandbox, skills, subagents, and security
- Example model configurations (`configs/model-examples.yaml`) including OMLX
- Sample workspace
- Ready-to-use `.env` with demo admin credentials (`admin@deerflow.demo` / `DeerFlowLab1!`)
- Start script defaults the admin prompt to those credentials and creates the account on startup
- Admin account is created automatically on startup from `.env` (no prompt). Set `SKIP_ADMIN=1` to skip.
- Model `api_key` is always written as a quoted string. Existing bare numbers in `config.yaml` are quoted before start (fixes Pydantic `string_type` on values like `1234`).
- Admin initialize follows HTTP redirects (nginx 301 on /api/v1/auth/*) so the account is actually created
- Menu prompts re-ask until a valid option is entered (empty or invalid input is rejected)
- Start script loads `ADMIN_*` from the lab-root `.env` (not only `deer-flow/.env`)
- Start script warns if the password is on DeerFlow’s common-password blocklist
- Expanded README overview of DeerFlow (what it is, free/open-source status, capabilities, and trade-offs)

### Notes
- DeerFlow itself does not auto-create the admin from environment variables. The start script calls the official initialize API after the stack is healthy when credentials are present.
- Requires a full DeerFlow source tree (Makefile) because the project wraps the official Docker workflow.
- Change the demo password before exposing the instance beyond localhost.

---

## Future versions

(placeholder — add entries above this line for subsequent releases)
