# Version History

**Current version:** v0r1m5

## Changelog

### v0r1m5 (2026-12-30)

- Each stack uses its own Compose project name:
  - Pi → `pi-dev`
  - DeerFlow → `deer-flow-dev`
  - n8n-mcp → `n8n-mcp-dev`
- n8n start script detects encryption-key mismatch and offers to reset the volume.

### v0r1m4 (2026-12-30)

- Added global cleanup script `shared/scripts/clean-all.sh` that stops all deployments (Pi, DeerFlow, n8n-mcp).
- Optional `--volumes` flag removes persistent volumes.

### v0r1m3 (2026-12-30)

- All Docker Compose stacks use the project name `argus-ai-harness` so containers appear under one space in Docker Desktop.
- DeerFlow start script exports `COMPOSE_PROJECT_NAME=argus-ai-harness`.

### v0r1m2 (2026-12-30)

- Improved the top-level `README.md` to match the monorepo structure and document all current components (Pi, DeerFlow, n8n-mcp).
- Added architecture images to `artifacts/` and linked them from the README and component READMEs.
- Updated each lab’s README with its monorepo location and a relevant image.

### v0r1m0 (2026-12-30)

- Reorganized the repository into a clearer structure for long-term growth:
  - `harnesses/` for core agent harnesses (Pi, DeerFlow)
  - `integrations/` for companion tools (n8n-mcp)
  - `shared/` for reusable scripts (port-check helper)
- Each component keeps its own `VERSION.md` with independent release numbers.
- Added a shared port-availability helper used by the labs.

## Notes

- Version format: `v{major}r{revision}m{minor}`
- Individual labs continue to version independently.
