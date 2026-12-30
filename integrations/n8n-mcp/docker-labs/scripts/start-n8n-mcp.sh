#!/bin/bash
# Interactive setup + start for n8n + n8n-mcp
# Supports the same model platform choices as the Pi and DeerFlow labs:
# cloud providers or local endpoints (Ollama, OMLX, or any OpenAI-compatible server).

set -e

if [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]]; then
  RED=$'\033[0;31m'
  GREEN=$'\033[0;32m'
  YELLOW=$'\033[0;33m'
  ORANGE=$'\033[0;33m'   # bright yellow approximates orange on most terminals
  BLUE=$'\033[0;34m'
  CYAN=$'\033[0;36m'
  PURPLE=$'\033[0;35m'   # purple / magenta for commands to execute
  BOLD=$'\033[1m'
  RESET=$'\033[0m'
else
  RED='' GREEN='' YELLOW='' ORANGE='' BLUE='' CYAN='' PURPLE='' BOLD='' RESET=''
fi

info()    { echo -e "${CYAN}${*}${RESET}"; }
success() { echo -e "${GREEN}${*}${RESET}"; }
warn()    { echo -e "${YELLOW}${*}${RESET}"; }
error()   { echo -e "${RED}${*}${RESET}"; }
title()   { echo -e "${BOLD}${BLUE}${*}${RESET}"; }

# Helper to set or update a key in .env
set_env() {
  local key="$1"
  local value="$2"
  if grep -q "^${key}=" .env 2>/dev/null; then
    sed -i.bak "s|^${key}=.*|${key}=${value}|" .env
  else
    echo "${key}=${value}" >> .env
  fi
}

# Ask until the user enters one of the allowed options.
# Usage: ask_choice "prompt" "1|2|3"  -> sets REPLY
ask_choice() {
  local prompt="$1"
  local allowed="$2"
  local answer
  while true; do
    read -rp "$(echo -e "${CYAN}${prompt}${RESET}")" answer
    # Trim whitespace
    answer="${answer#"${answer%%[![:space:]]*}"}"
    answer="${answer%"${answer##*[![:space:]]}"}"
    if [ -n "$answer" ] && [[ "|$allowed|" == *"|$answer|"* ]]; then
      REPLY="$answer"
      return 0
    fi
    warn "Invalid choice. Please enter one of: ${allowed//|/, }"
  done
}

# ---------------------------------------------------------------------------
# Port availability check
# Returns 0 if the port is free, 1 if it is in use.
# ---------------------------------------------------------------------------
port_in_use() {
  local port="$1"
  if command -v lsof >/dev/null 2>&1; then
    lsof -iTCP:"$port" -sTCP:LISTEN -P -n >/dev/null 2>&1
  elif command -v ss >/dev/null 2>&1; then
    ss -ltn | grep -q ":${port} "
  else
    python3 -c "import socket; s=socket.socket(); r=s.connect_ex(('127.0.0.1', int('$port'))); s.close(); exit(0 if r==0 else 1)" >/dev/null 2>&1
  fi
}

# Check a port and optionally let the user pick a free one.
# Sets the variable named by $2 to the final port.
# Usage: ensure_port_free "N8N_PORT" "5678"
ensure_port_free() {
  local var_name="$1"
  local default_port="$2"
  local current_port
  current_port=$(grep -E "^${var_name}=" .env 2>/dev/null | cut -d= -f2- | tr -d '"' || true)
  current_port=${current_port:-$default_port}

  if port_in_use "$current_port"; then
    warn "Port ${current_port} (${var_name}) is already in use."
    echo "  ${BOLD}1)${RESET} Choose a different port"
    echo "  ${BOLD}2)${RESET} Continue anyway (may fail)"
    ask_choice "Choose [1/2]: " "1|2"
    if [[ "$REPLY" != "2" ]]; then
      local suggested=$((current_port + 1))
      read -rp "$(echo -e "${CYAN}New port for ${var_name} [${suggested}]: ${RESET}")" new_port
      current_port=${new_port:-$suggested}
      # Keep asking until free or user insists
      while port_in_use "$current_port"; do
        warn "Port ${current_port} is also in use."
        read -rp "$(echo -e "${CYAN}Try another port [${suggested}]: ${RESET}")" new_port
        current_port=${new_port:-$suggested}
      done
      set_env "$var_name" "$current_port"
      success "${var_name} set to ${current_port}"
    fi
  else
    info "Port ${current_port} (${var_name}) is free."
  fi
}

title "=========================================="
title "  n8n + n8n-mcp — Interactive Setup"
title "=========================================="
echo ""

if [ ! -f .env ]; then
  warn "No .env found. Copying from .env.example..."
  cp .env.example .env
  success "Created .env"
fi

# ---------------------------------------------------------------------------
# Required secrets for n8n + MCP
# ---------------------------------------------------------------------------
if ! grep -q "^AUTH_TOKEN=.\+" .env; then
  info "Generating AUTH_TOKEN..."
  token=$(openssl rand -base64 32)
  set_env AUTH_TOKEN "$token"
  success "AUTH_TOKEN generated and saved"
else
  success "AUTH_TOKEN already set"
fi

# ---------------------------------------------------------------------------
# Encryption key handling
# If a volume already exists with a different key, n8n will refuse to start.
# Detect that and offer to reset the volume.
# ---------------------------------------------------------------------------
if ! grep -q "^N8N_ENCRYPTION_KEY=.\+" .env; then
  info "Generating N8N_ENCRYPTION_KEY..."
  key=$(openssl rand -hex 32)
  set_env N8N_ENCRYPTION_KEY "$key"
  success "N8N_ENCRYPTION_KEY generated and saved"
else
  success "N8N_ENCRYPTION_KEY already set"
fi

# ---------------------------------------------------------------------------
# Model platform configuration (same style as Pi / DeerFlow)
# ---------------------------------------------------------------------------
echo ""
title "How do you want to configure the model?"
echo ""
echo "  ${BOLD}1)${RESET} Cloud provider (Anthropic, OpenAI, Google, etc.)"
echo "  ${BOLD}2)${RESET} Local model (Ollama, OMLX, vLLM, LM Studio, etc.)"
echo "  ${BOLD}3)${RESET} Skip setup and start with existing configuration"
echo ""
ask_choice "Choose [1/2/3]: " "1|2|3"
choice="$REPLY"

case "$choice" in
  1)
    echo ""
    title "--- Cloud Provider Setup ---"
    info "Supported examples: anthropic, openai, google, groq, together, etc."
    read -rp "$(echo -e "${CYAN}Provider name (default: anthropic): ${RESET}")" provider
    provider=${provider:-anthropic}
    set_env LLM_PROVIDER "$provider"

    case "$provider" in
      anthropic)
        read -rp "$(echo -e "${CYAN}ANTHROPIC_API_KEY: ${RESET}")" key
        set_env ANTHROPIC_API_KEY "$key"
        success "Anthropic API key saved to .env"
        ;;
      openai)
        read -rp "$(echo -e "${CYAN}OPENAI_API_KEY: ${RESET}")" key
        set_env OPENAI_API_KEY "$key"
        success "OpenAI API key saved to .env"
        ;;
      google)
        read -rp "$(echo -e "${CYAN}GOOGLE_API_KEY: ${RESET}")" key
        set_env GOOGLE_API_KEY "$key"
        success "Google API key saved to .env"
        ;;
      *)
        warn "For other providers, set the corresponding *_API_KEY in .env manually."
        read -rp "Press Enter to continue..."
        ;;
    esac
    success "Cloud provider configured."
    ;;

  2)
    echo ""
    title "--- Local Model Setup ---"
    echo ""
    echo "  ${BOLD}a)${RESET} Ollama"
    echo "  ${BOLD}b)${RESET} OMLX (Apple Silicon / MLX)"
    echo "  ${BOLD}c)${RESET} Other OpenAI-compatible endpoint"
    echo ""
    ask_choice "Choose [a/b/c]: " "a|A|b|B|c|C"
    local_choice="$REPLY"

    case "$local_choice" in
      a|A)
        provider_name="ollama"
        default_url="http://host.docker.internal:11434"
        default_model="llama3.2:3b"
        ;;
      b|B)
        provider_name="omlx"
        default_url="http://host.docker.internal:8383/v1"
        default_model="gemma-4-31B-it-oQ4e-mtp"
        ;;
      *)
        provider_name="openai-compatible"
        default_url="http://host.docker.internal:8000/v1"
        default_model="your-model"
        ;;
    esac

    set_env LLM_PROVIDER "$provider_name"

    read -rp "$(echo -e "${CYAN}Base URL [${default_url}]: ${RESET}")" base_url
    base_url=${base_url:-$default_url}

    read -rp "$(echo -e "${CYAN}Model ID [${default_model}]: ${RESET}")" model_id
    model_id=${model_id:-$default_model}

    read -rp "$(echo -e "${CYAN}API key (dummy is fine for most local servers) [local]: ${RESET}")" api_key
    api_key=${api_key:-local}

    case "$provider_name" in
      ollama)
        set_env OLLAMA_BASE_URL "$base_url"
        set_env OLLAMA_MODEL "$model_id"
        ;;
      omlx)
        set_env OMLX_BASE_URL "$base_url"
        set_env OMLX_MODEL "$model_id"
        ;;
      *)
        set_env OPENAI_BASE_URL "$base_url"
        set_env OPENAI_MODEL "$model_id"
        set_env OPENAI_API_KEY "$api_key"
        ;;
    esac
    set_env LLM_API_KEY "$api_key"
    success "Local model configured and saved to .env"
    ;;

  *)
    info "Skipping model setup. Using existing configuration..."
    ;;
esac

# ---------------------------------------------------------------------------
# Port availability check (before starting containers)
# ---------------------------------------------------------------------------
echo ""
title "Checking port availability..."
ensure_port_free "N8N_PORT" "5678"
ensure_port_free "MCP_PORT" "3000"

# Keep WEBHOOK_URL in sync with the chosen N8N_PORT
n8n_port=$(grep -E '^N8N_PORT=' .env 2>/dev/null | cut -d= -f2- | tr -d '"' || true)
n8n_port=${n8n_port:-5678}
set_env WEBHOOK_URL "http://localhost:${n8n_port}/"

# ---------------------------------------------------------------------------
# Start the stack
# ---------------------------------------------------------------------------
echo ""
info "Starting n8n and n8n-mcp..."
if ! docker compose up -d; then
  error "docker compose up failed."
  echo ""
  warn "Checking n8n logs..."
  docker compose logs n8n --tail 40 || true
  echo ""
  if docker compose logs n8n 2>/dev/null | grep -q "Mismatching encryption keys"; then
    error "Encryption key mismatch detected."
    warn "An older n8n volume has a different key than the one in .env."
    echo ""
    echo "  ${BOLD}1)${RESET} Remove the old volume and start fresh (recommended)"
    echo "  ${BOLD}2)${RESET} Stop here"
    ask_choice "Choose [1/2]: " "1|2"
    if [[ "$REPLY" == "1" ]]; then
      info "Removing volumes..."
      docker compose down -v
      info "Starting again with a clean volume..."
      docker compose up -d
    else
      exit 1
    fi
  else
    exit 1
  fi
fi

echo ""
success "Stack is starting!"
echo ""
info "n8n UI:      ${PURPLE}http://localhost:${n8n_port}${RESET}"
mcp_port=$(grep -E '^MCP_PORT=' .env 2>/dev/null | cut -d= -f2- | tr -d '"' || true)
mcp_port=${mcp_port:-3000}
info "MCP health:  ${PURPLE}http://localhost:${mcp_port}/health${RESET}"
echo ""
title "--- Generate a temporary n8n API key ---"
echo -e "${RED}n8n does not allow pre-generating an API key via environment variables or CLI.${RESET}"
echo "After the UI is ready:"

# Read admin credentials from .env (can be changed there if needed)
admin_email=$(grep -E '^ADMIN_EMAIL=' .env 2>/dev/null | cut -d= -f2- | tr -d '"' || true)
admin_password=$(grep -E '^ADMIN_PASSWORD=' .env 2>/dev/null | cut -d= -f2- | tr -d '"' || true)
admin_email=${admin_email:-admin@n8n.demo}
admin_password=${admin_password:-N8NLab1!}

echo -e "${ORANGE}  1. Open ${CYAN}http://localhost:${n8n_port}${ORANGE} and complete the setup wizard using:${RESET}"
echo -e "${ORANGE}     Email:    ${CYAN}${admin_email}${RESET}"
echo -e "${ORANGE}     Password: ${CYAN}${admin_password}${RESET}"
echo -e "${ORANGE}     (You can change these values in the ${CYAN}.env${ORANGE} file if needed.)${RESET}"
echo -e "${ORANGE}  2. Go to Settings → API (or Instance settings → n8n API).${RESET}"
echo -e "${ORANGE}  3. Click Create API Key, give it a label, and copy the key.${RESET}"
echo -e "${ORANGE}  4. Add it to .env as:${RESET}"
echo -e "${ORANGE}     ${CYAN}N8N_API_KEY=your-copied-key${RESET}"
echo -e "${ORANGE}  5. Restart the MCP container so it picks up the key:${RESET}"
echo -e "${ORANGE}     ${PURPLE}docker compose restart n8n-mcp${RESET}"
echo ""
info "The key is required for the full set of n8n_* management tools in n8n-mcp."
echo ""
info "To view logs: ${PURPLE}docker compose logs -f${RESET}"
info "To stop:      ${PURPLE}./scripts/stop-n8n-mcp.sh${RESET}"
