#!/bin/bash
# Stop all n8n + n8n-mcp containers and optionally clean up.

set -e

if [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]]; then
  RED=$'\033[0;31m'
  GREEN=$'\033[0;32m'
  YELLOW=$'\033[0;33m'
  BLUE=$'\033[0;34m'
  CYAN=$'\033[0;36m'
  PURPLE=$'\033[0;35m'   # purple / magenta for commands to execute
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
title "  n8n + n8n-mcp — Stop All"
title "=========================================="
echo ""

info "Stopping containers..."
docker compose down

echo ""
success "All services stopped."
echo ""
warn "Persistent volumes are kept."
echo "To remove them (destructive):"
echo -e "  ${PURPLE}docker volume rm n8n-mcp-docker-labs_n8n_data n8n-mcp-docker-labs_n8n-mcp-data${RESET}"
echo ""
info "Done."
