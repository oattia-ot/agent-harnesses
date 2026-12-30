#!/bin/bash
# Stop the DeerFlow Docker stack cleanly.

set -e

if [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]]; then
  GREEN=$'\033[0;32m'
  YELLOW=$'\033[0;33m'
  CYAN=$'\033[0;36m'
  BOLD=$'\033[1m'
  RESET=$'\033[0m'
else
  GREEN='' YELLOW='' CYAN='' BOLD='' RESET=''
fi

info()    { echo -e "${CYAN}${*}${RESET}"; }
success() { echo -e "${GREEN}${*}${RESET}"; }
warn()    { echo -e "${YELLOW}${*}${RESET}"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB_ROOT="$(dirname "$SCRIPT_DIR")"
DEERFLOW_DIR="$LAB_ROOT/deer-flow"

echo ""
echo -e "${BOLD}Stopping DeerFlow...${RESET}"

if [ ! -d "$DEERFLOW_DIR" ]; then
  warn "No deer-flow directory found at $DEERFLOW_DIR"
  exit 0
fi

cd "$DEERFLOW_DIR" || exit 1

if [ ! -f Makefile ]; then
  warn "No Makefile in $DEERFLOW_DIR — cannot run make docker-stop"
  exit 1
fi

info "Running make docker-stop..."
if make docker-stop; then
  success "DeerFlow stopped."
else
# Always target the shared project name
export COMPOSE_PROJECT_NAME=argus-ai-harness

warn "make docker-stop failed. Trying docker compose down as fallback..."
  if [ -f docker/docker-compose-dev.yaml ]; then
    docker compose -f docker/docker-compose-dev.yaml down || true
  fi
  if [ -f docker/docker-compose.yaml ]; then
    docker compose -f docker/docker-compose.yaml down || true
  fi
  success "Fallback stop completed."
fi

echo ""
info "Data volumes are preserved. To remove them later:"
info "  docker volume ls | grep deer-flow"
echo ""
