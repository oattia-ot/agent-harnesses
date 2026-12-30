#!/bin/bash
# Global cleanup for all agent-harnesses deployments.
# Stops and removes containers for Pi, DeerFlow, and n8n-mcp.
# Optionally removes volumes (destructive).

set -e

# Resolve repo root (two levels up from this script)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

if [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]]; then
  RED=$'\033[0;31m'
  GREEN=$'\033[0;32m'
  YELLOW=$'\033[0;33m'
  BLUE=$'\033[0;34m'
  CYAN=$'\033[0;36m'
  PURPLE=$'\033[0;35m'
  BOLD=$'\033[1m'
  RESET=$'\033[0m'
else
  RED='' GREEN='' YELLOW='' BLUE='' CYAN='' PURPLE='' BOLD='' RESET=''
fi

info()    { echo -e "${CYAN}${*}${RESET}"; }
success() { echo -e "${GREEN}${*}${RESET}"; }
warn()    { echo -e "${YELLOW}${*}${RESET}"; }
error()   { echo -e "${RED}${*}${RESET}"; }
title()   { echo -e "${BOLD}${BLUE}${*}${RESET}"; }

title "=========================================="
title "  Agent Harnesses — Clean All Deployments"
title "=========================================="
echo ""
info "Repo root: $REPO_ROOT"
echo ""

# ---------------------------------------------------------------------------
# Stop each lab
# ---------------------------------------------------------------------------
stop_lab() {
  local name="$1"
  local dir="$2"
  local stop_script="$3"

  if [ ! -d "$dir" ]; then
    warn "$name: directory not found, skipping"
    return
  fi

  info "Stopping $name..."
  if [ -x "$dir/$stop_script" ]; then
    (cd "$dir" && "./$stop_script") || warn "$name: stop script returned non-zero"
  elif [ -f "$dir/docker-compose.yml" ]; then
    (cd "$dir" && COMPOSE_PROJECT_NAME=argus-ai-harness docker compose down) || true
  else
    warn "$name: no stop script or compose file"
  fi
  success "$name stopped"
  echo ""
}

stop_lab "Pi"       "$REPO_ROOT/harnesses/pi/docker-labs"           "scripts/stop-pi.sh"
stop_lab "DeerFlow" "$REPO_ROOT/harnesses/deerflow/docker-labs"     "scripts/stop-deerflow.sh"
stop_lab "n8n-mcp"  "$REPO_ROOT/integrations/n8n-mcp/docker-labs"   "scripts/stop-n8n-mcp.sh"

# ---------------------------------------------------------------------------
# Extra: remove any leftover containers in the argus-ai-harness project
# ---------------------------------------------------------------------------
info "Removing leftover containers from known projects..."
for proj in pi-dev n8n-mcp-dev deer-flow-dev argus-ai-harness; do
  docker ps -a --filter "label=com.docker.compose.project=${proj}" -q | xargs -r docker rm -f || true
done
success "Leftover containers removed"
echo ""

# ---------------------------------------------------------------------------
# Optional volume cleanup
# ---------------------------------------------------------------------------
echo "Volumes are kept by default."
echo -e "To also remove volumes (destructive), re-run with ${PURPLE}--volumes${RESET}"
echo ""

if [[ "${1:-}" == "--volumes" ]]; then
  warn "Removing volumes for known projects..."
  for proj in pi-dev n8n-mcp-dev deer-flow-dev argus-ai-harness; do
    docker volume ls --filter "label=com.docker.compose.project=${proj}" -q | xargs -r docker volume rm || true
  done
  for vol in n8n_data n8n-mcp-data pi-agent-home ollama_data; do
    docker volume rm "$vol" 2>/dev/null || true
  done
  success "Volumes removed"
  echo ""
fi

success "All deployments cleaned."
echo ""
info "To start again:"
echo -e "  ${PURPLE}cd harnesses/pi/docker-labs && ./scripts/start-pi.sh${RESET}"
echo -e "  ${PURPLE}cd harnesses/deerflow/docker-labs && ./scripts/start-deerflow.sh${RESET}"
echo -e "  ${PURPLE}cd integrations/n8n-mcp/docker-labs && ./scripts/start-n8n-mcp.sh${RESET}"
