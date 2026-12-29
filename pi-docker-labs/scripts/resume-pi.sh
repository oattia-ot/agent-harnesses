#!/bin/bash
# Resume the latest Pi session

set -e

# Color setup
if [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]]; then
  CYAN=$'\033[0;36m'
  GREEN=$'\033[0;32m'
  RESET=$'\033[0m'
else
  CYAN='' GREEN='' RESET=''
fi

echo -e "${CYAN}Resuming the most recent Pi session...${RESET}"
echo -e "${GREEN}(Sessions are stored in the pi-agent-home volume)${RESET}"
echo ""

docker compose run --rm -it pi -c "$@"
