#!/bin/bash
# Interactive setup + start for DeerFlow SuperAgent
# Handles incomplete checkouts and GitHub access problems.

set -e

# ---------------------------------------------------------------------------
# Color setup
# ---------------------------------------------------------------------------
if [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]]; then
  RED=$'\033[0;31m'
  GREEN=$'\033[0;32m'
  YELLOW=$'\033[0;33m'
  BLUE=$'\033[0;34m'
  CYAN=$'\033[0;36m'
  BOLD=$'\033[1m'
  RESET=$'\033[0m'
else
  RED='' GREEN='' YELLOW='' BLUE='' CYAN='' BOLD='' RESET=''
fi

info()    { echo -e "${CYAN}${*}${RESET}"; }
success() { echo -e "${GREEN}${*}${RESET}"; }
warn()    { echo -e "${YELLOW}${*}${RESET}"; }
error()   { echo -e "${RED}${*}${RESET}"; }
title()   { echo -e "${BOLD}${BLUE}${*}${RESET}"; }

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
echo ""
title "=========================================="
title "  DeerFlow SuperAgent — Interactive Setup"
title "=========================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB_ROOT="$(dirname "$SCRIPT_DIR")"
DEERFLOW_DIR="$LAB_ROOT/deer-flow"

# ---------------------------------------------------------------------------
# Helper: check if a directory looks like a full DeerFlow checkout
# ---------------------------------------------------------------------------
is_full_checkout() {
  local dir="$1"
  [ -d "$dir" ] && [ -f "$dir/Makefile" ] && [ -f "$dir/config.example.yaml" ]
}

# ---------------------------------------------------------------------------
# Obtain a full DeerFlow checkout
# ---------------------------------------------------------------------------
if is_full_checkout "$DEERFLOW_DIR"; then
  success "Using existing full DeerFlow checkout at $DEERFLOW_DIR"
else
  if [ -d "$DEERFLOW_DIR" ]; then
    warn "Existing directory at $DEERFLOW_DIR is incomplete (missing Makefile)."
    echo "  Contents:"
    ls -la "$DEERFLOW_DIR" | head -20
    echo ""
    echo "  ${BOLD}1)${RESET} Remove it and try to clone again"
    echo "  ${BOLD}2)${RESET} Point to an existing full DeerFlow checkout elsewhere"
    echo "  ${BOLD}3)${RESET} Exit and fix manually"
    echo ""
    ask_choice "Choose [1/2/3]: " "1|2|3"
    incomplete_choice="$REPLY"

    case "$incomplete_choice" in
      1)
        info "Removing incomplete directory..."
        rm -rf "$DEERFLOW_DIR"
        ;;
      2)
        read -rp "$(echo -e "${CYAN}Path to full DeerFlow checkout: ${RESET}")" alt_path
        if is_full_checkout "$alt_path"; then
          info "Using $alt_path"
          # Symlink so the rest of the script works unchanged
          ln -sfn "$alt_path" "$DEERFLOW_DIR"
          success "Linked $DEERFLOW_DIR -> $alt_path"
        else
          error "That path does not look like a full DeerFlow checkout (need Makefile + config.example.yaml)."
          exit 1
        fi
        ;;
      *)
        info "Exiting. You can:"
        echo "  - Download a release tarball from a mirror and extract it to $DEERFLOW_DIR"
        echo "  - Or clone when GitHub is reachable:"
        echo "    git clone https://github.com/bytedance/deer-flow.git $DEERFLOW_DIR"
        exit 0
        ;;
    esac
  fi

  # Try to clone if we still don't have a full checkout
  if ! is_full_checkout "$DEERFLOW_DIR"; then
    info "Attempting to clone from GitHub..."
    if git clone --depth 1 https://github.com/bytedance/deer-flow.git "$DEERFLOW_DIR" 2>/tmp/deerflow-clone.err; then
      success "Cloned to $DEERFLOW_DIR"
    else
      error "GitHub clone failed (network or access blocked)."
      echo ""
      warn "Alternatives:"
      echo "  1. Download a source tarball from a mirror (if you have one) and extract it to:"
      echo "     $DEERFLOW_DIR"
      echo ""
      echo "  2. If you already have DeerFlow cloned somewhere else, re-run this script"
      echo "     and choose option 2 to point at that directory."
      echo ""
      echo "  3. Use a proxy / VPN and retry the clone:"
      echo "     git clone --depth 1 https://github.com/bytedance/deer-flow.git $DEERFLOW_DIR"
      echo ""
      if [ -s /tmp/deerflow-clone.err ]; then
        echo "Clone error:"
        cat /tmp/deerflow-clone.err
      fi
      exit 1
    fi
  fi
fi

# Final verification
if ! is_full_checkout "$DEERFLOW_DIR"; then
  error "Still no valid DeerFlow checkout at $DEERFLOW_DIR"
  exit 1
fi

cd "$DEERFLOW_DIR" || { error "Cannot enter $DEERFLOW_DIR"; exit 1; }
success "Working directory: $(pwd)"

# ---------------------------------------------------------------------------
# Ensure .env and config.yaml
# ---------------------------------------------------------------------------
if [ ! -f .env ] && [ -f .env.example ]; then
  cp .env.example .env
  success "Created .env from .env.example"
fi

if [ ! -f config.yaml ] && [ -f config.example.yaml ]; then
  cp config.example.yaml config.yaml
  success "Created config.yaml from config.example.yaml"
fi

# ---------------------------------------------------------------------------
# Model configuration
# ---------------------------------------------------------------------------
echo ""
title "How do you want to configure the model?"
echo ""
echo "  ${BOLD}1)${RESET} Cloud provider (OpenAI, Anthropic, Google, DeepSeek, etc.)"
echo "  ${BOLD}2)${RESET} Local model (Ollama, OMLX, vLLM, LM Studio, etc.)"
echo "  ${BOLD}3)${RESET} Skip and use existing configuration"
echo ""
ask_choice "Choose [1/2/3]: " "1|2|3"
choice="$REPLY"

case "$choice" in
  1)
    echo ""
    title "--- Cloud Provider Setup ---"
    read -rp "$(echo -e "${CYAN}Provider name (default: openai): ${RESET}")" provider
    provider=${provider:-openai}

    case "$provider" in
      openai)
        read -rp "$(echo -e "${CYAN}OPENAI_API_KEY: ${RESET}")" key
        if grep -q "^OPENAI_API_KEY=" .env 2>/dev/null; then
          sed -i.bak "s|^OPENAI_API_KEY=.*|OPENAI_API_KEY=$key|" .env
        else
          echo "OPENAI_API_KEY=$key" >> .env
        fi
        success "OpenAI API key saved"
        ;;
      anthropic)
        read -rp "$(echo -e "${CYAN}ANTHROPIC_API_KEY: ${RESET}")" key
        if grep -q "^ANTHROPIC_API_KEY=" .env 2>/dev/null; then
          sed -i.bak "s|^ANTHROPIC_API_KEY=.*|ANTHROPIC_API_KEY=$key|" .env
        else
          echo "ANTHROPIC_API_KEY=$key" >> .env
        fi
        success "Anthropic API key saved"
        ;;
      *)
        warn "Add the corresponding *_API_KEY to .env and configure config.yaml manually."
        ;;
    esac
    ;;

  2)
    echo ""
    title "--- Local Model Setup ---"
    info "Containers use host.docker.internal to reach services on your host."
    echo ""
    echo "  ${BOLD}a)${RESET} Ollama          (default http://host.docker.internal:11434/v1)"
    echo "  ${BOLD}b)${RESET} OMLX            (default http://host.docker.internal:8383/v1)"
    echo "  ${BOLD}c)${RESET} Other OpenAI-compatible endpoint"
    echo ""
    ask_choice "Choose [a/b/c]: " "a|A|b|B|c|C"
    local_choice="$REPLY"

    case "$local_choice" in
      a|A)
        provider_label="ollama"
        default_url="http://host.docker.internal:11434/v1"
        default_model="llama3.2:3b"
        ;;
      b|B)
        provider_label="omlx"
        default_url="http://host.docker.internal:8383/v1"
        default_model="gemma-4-31B-it-oQ4e-mtp"
        ;;
      *)
        provider_label="local"
        default_url="http://host.docker.internal:8000/v1"
        default_model="your-model"
        ;;
    esac

    read -rp "$(echo -e "${CYAN}Base URL [${default_url}]: ${RESET}")" base_url
    base_url=${base_url:-$default_url}

    read -rp "$(echo -e "${CYAN}Model ID [${default_model}]: ${RESET}")" model_id
    model_id=${model_id:-$default_model}

    read -rp "$(echo -e "${CYAN}API key (dummy is fine) [local]: ${RESET}")" api_key
    api_key=${api_key:-local}

    # YAML treats bare numbers as integers. Pydantic requires api_key to be a string.
    yaml_quote() {
      local v="$1"
      v=${v//\\/\\\\}
      v=${v//\"/\\\"}
      printf '"%s"' "$v"
    }

    safe_name=$(echo "${provider_label}-${model_id}" | tr ':/' '-' | tr -cd '[:alnum:]-_')

    MODEL_BLOCK=$(cat <<EOF

# Added by deerflow-docker-labs start script
models:
  - name: $(yaml_quote "$safe_name")
    display_name: $(yaml_quote "${provider_label} ${model_id}")
    use: langchain_openai:ChatOpenAI
    model: $(yaml_quote "$model_id")
    base_url: $(yaml_quote "$base_url")
    api_key: $(yaml_quote "$api_key")
    request_timeout: 600.0
    max_retries: 2
EOF
)

    if [ -f config.yaml ]; then
      cp config.yaml "config.yaml.bak.$(date +%s)"
      if grep -q "# Added by deerflow-docker-labs start script" config.yaml; then
        sed -i.bak '/# Added by deerflow-docker-labs start script/,$d' config.yaml
      fi
      if grep -q "^models:" config.yaml; then
        warn "config.yaml already has a models: section. Appending a marked entry."
      fi
      printf '%s\n' "$MODEL_BLOCK" >> config.yaml
      success "Model entry written to config.yaml"
    else
      printf '%s\n' "$MODEL_BLOCK" > config.yaml
      success "Created config.yaml with model entry"
    fi

    echo ""
    info "Wrote:"
    echo "$MODEL_BLOCK"
    ;;

  *)
    info "Skipping model setup."
    ;;
esac

# ---------------------------------------------------------------------------
# Admin account — created automatically on startup
# Defaults: admin@deerflow.demo / DeerFlowLab1!
# Set SKIP_ADMIN=1 to skip. DeerFlow itself does not create the admin from env;
# this script calls POST /api/v1/auth/initialize after the stack is up.
# ---------------------------------------------------------------------------
echo ""
title "Admin account (created on startup)"
echo ""

DEFAULT_ADMIN_EMAIL="admin@deerflow.demo"
DEFAULT_ADMIN_PASSWORD="DeerFlowLab1!"

# Load existing values — prefer lab-root .env, then deer-flow/.env
load_env_var() {
  local key="$1"
  local val=""
  if [ -f "$LAB_ROOT/.env" ]; then
    val=$(grep -E "^${key}=" "$LAB_ROOT/.env" 2>/dev/null | head -1 | cut -d= -f2- | tr -d '"' || true)
  fi
  if [ -z "$val" ] && [ -f .env ]; then
    val=$(grep -E "^${key}=" .env 2>/dev/null | head -1 | cut -d= -f2- | tr -d '"' || true)
  fi
  echo "$val"
}

ADMIN_EMAIL=$(load_env_var ADMIN_EMAIL)
ADMIN_PASSWORD=$(load_env_var ADMIN_PASSWORD)
SKIP_ADMIN=$(load_env_var SKIP_ADMIN)

ADMIN_EMAIL=${ADMIN_EMAIL:-$DEFAULT_ADMIN_EMAIL}
ADMIN_PASSWORD=${ADMIN_PASSWORD:-$DEFAULT_ADMIN_PASSWORD}

# Common-password check (matches DeerFlow blocklist, case-insensitive)
is_common_password() {
  local p
  p=$(echo "$1" | tr '[:upper:]' '[:lower:]')
  case "$p" in
    password|password1|password12|password123|password1234|12345678|123456789|1234567890|\
    qwerty12|qwertyui|qwerty123|abc12345|abcd1234|iloveyou|letmein1|welcome1|welcome123|\
    admin123|administrator|passw0rd|p@ssw0rd|monkey12|trustno1|sunshine|princess|football|\
    baseball|superman|batman123|starwars|dragon123|master123|shadow12|michael1|jennifer|computer)
      return 0 ;;
    *) return 1 ;;
  esac
}

if [ "$SKIP_ADMIN" = "1" ] || [ "$SKIP_ADMIN" = "true" ]; then
  info "SKIP_ADMIN is set — not creating an admin. Visit /setup later."
  ADMIN_EMAIL=""
  ADMIN_PASSWORD=""
else
  if is_common_password "$ADMIN_PASSWORD"; then
    warn "Password is on DeerFlow's common-password blocklist. Using ${DEFAULT_ADMIN_PASSWORD}."
    ADMIN_PASSWORD="$DEFAULT_ADMIN_PASSWORD"
  fi
  success "Will create admin on startup: ${ADMIN_EMAIL}"
fi

if [ -n "$ADMIN_EMAIL" ] && [ -n "$ADMIN_PASSWORD" ]; then
  if [ ${#ADMIN_PASSWORD} -lt 8 ]; then
    warn "Password is shorter than 8 characters. DeerFlow will reject it."
  fi
  if is_common_password "$ADMIN_PASSWORD"; then
    warn "Password is on DeerFlow's common-password blocklist and will be rejected."
    warn "Examples of rejected passwords: Passw0rd, password123, admin123"
    warn "Using default ${DEFAULT_ADMIN_PASSWORD} instead."
    ADMIN_PASSWORD="$DEFAULT_ADMIN_PASSWORD"
  fi

  # Persist to both lab-root .env and deer-flow/.env so later runs pick them up
  for envfile in "$LAB_ROOT/.env" .env; do
    [ -f "$envfile" ] || touch "$envfile"
    if grep -q "^ADMIN_EMAIL=" "$envfile" 2>/dev/null; then
      sed -i.bak "s|^ADMIN_EMAIL=.*|ADMIN_EMAIL=$ADMIN_EMAIL|" "$envfile"
    else
      echo "ADMIN_EMAIL=$ADMIN_EMAIL" >> "$envfile"
    fi
    if grep -q "^ADMIN_PASSWORD=" "$envfile" 2>/dev/null; then
      sed -i.bak "s|^ADMIN_PASSWORD=.*|ADMIN_PASSWORD=$ADMIN_PASSWORD|" "$envfile"
    else
      echo "ADMIN_PASSWORD=$ADMIN_PASSWORD" >> "$envfile"
    fi
  done
  success "Admin credentials saved (email: ${ADMIN_EMAIL})"
fi

# ---------------------------------------------------------------------------
# Port check
# ---------------------------------------------------------------------------
echo ""
title "Starting DeerFlow Docker stack..."
echo ""

DEFAULT_PORT=2026
PORT_TO_USE=${PORT:-$DEFAULT_PORT}

port_in_use() {
  if command -v lsof >/dev/null 2>&1; then
    lsof -iTCP:"$1" -sTCP:LISTEN -P -n >/dev/null 2>&1
  else
    python3 -c "import socket; s=socket.socket(); r=s.connect_ex(('127.0.0.1', int('$1'))); s.close(); exit(0 if r==0 else 1)" >/dev/null 2>&1
  fi
}

if port_in_use "$PORT_TO_USE"; then
  warn "Port $PORT_TO_USE is in use."
  echo "  ${BOLD}1)${RESET} Use a different port"
  echo "  ${BOLD}2)${RESET} Continue anyway"
  ask_choice "Choose [1/2]: " "1|2"
  port_choice="$REPLY"
  if [[ "$port_choice" != "2" ]]; then
    read -rp "$(echo -e "${CYAN}Port [2027]: ${RESET}")" new_port
    PORT_TO_USE=${new_port:-2027}
  fi
else
  info "Port $PORT_TO_USE is free."
fi

if [ -f .env ]; then
  if grep -q "^PORT=" .env; then
    sed -i.bak "s|^PORT=.*|PORT=$PORT_TO_USE|" .env
  else
    echo "PORT=$PORT_TO_USE" >> .env
  fi
fi
export PORT="$PORT_TO_USE"

# ---------------------------------------------------------------------------
# Start
# ---------------------------------------------------------------------------
cd "$DEERFLOW_DIR" || exit 1

# Quote bare numeric api_key values so Pydantic accepts them as strings.
# YAML parses "api_key: 1234" as an int; GuardedChatOpenAI requires a string.
if [ -f config.yaml ]; then
  if grep -qE '^[[:space:]]*api_key:[[:space:]]*[0-9]+[[:space:]]*$' config.yaml; then
    cp config.yaml "config.yaml.bak.$(date +%s)"
    sed -i.bak -E 's/^([[:space:]]*api_key:[[:space:]]*)([0-9]+)([[:space:]]*)$/\1"\2"\3/' config.yaml
    success "Quoted numeric api_key values in config.yaml (YAML was treating them as integers)."
  fi
fi

info "Running make docker-init..."
make docker-init || warn "docker-init had issues; continuing..."

# Keep DeerFlow under its own project name (deer-flow-dev)
export COMPOSE_PROJECT_NAME=deer-flow-dev

info "Running make docker-start (PORT=$PORT_TO_USE)..."
make docker-start || {
  warn "make docker-start failed."
  warn "Try: cd $DEERFLOW_DIR && PORT=$PORT_TO_USE make docker-start"
}

# ---------------------------------------------------------------------------
# Create admin via API if credentials were provided
# ---------------------------------------------------------------------------
if [ -n "$ADMIN_EMAIL" ] && [ -n "$ADMIN_PASSWORD" ]; then
  echo ""
  info "Waiting for DeerFlow to become ready, then creating admin account..."
  BASE_URL="http://127.0.0.1:${PORT_TO_USE}"

  # Wait up to ~120s. nginx often returns 301 (redirect); follow it.
  ready=0
  for i in $(seq 1 40); do
    code=$(curl -sL -o /dev/null -w "%{http_code}" "$BASE_URL/api/v1/auth/setup-status" 2>/dev/null || echo "000")
    case "$code" in
      200|429|301|302|307|308)
        ready=1
        break
        ;;
    esac
    sleep 3
  done

  if [ "$ready" -eq 1 ]; then
    http_code=""
    body=""
    for attempt in 1 2 3 4 5; do
      # -L follows 301/302 so initialize actually hits the API
      resp=$(curl -sL -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/auth/initialize" \
        -H "Content-Type: application/json" \
        -d "{\"email\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\"}" 2>/dev/null || true)
      http_code=$(echo "$resp" | tail -n1)
      body=$(echo "$resp" | sed '$d')
      case "$http_code" in
        201|409|400|422) break ;;
        *) sleep 5 ;;
      esac
    done

    case "$http_code" in
      201)
        success "Admin account created: $ADMIN_EMAIL"
        info "Password: ${ADMIN_PASSWORD}"
        info "You can now log in at $BASE_URL"
        ;;
      409)
        warn "An admin account already exists. Skipping creation."
        info "Log in at $BASE_URL with your existing credentials."
        ;;
      400|422)
        warn "Admin creation rejected (HTTP $http_code). Response:"
        echo "$body"
        warn "Create the admin manually at $BASE_URL/setup"
        ;;
      *)
        warn "Could not create admin (HTTP ${http_code:-unknown})."
        warn "Last response body: $body"
        warn "Create the admin manually at $BASE_URL/setup"
        ;;
    esac
  else
    warn "DeerFlow did not become ready in time. Create the admin manually at $BASE_URL/setup"
  fi
fi

echo ""
success "Done."
info "Open http://localhost:${PORT_TO_USE}"
if [ -n "$ADMIN_EMAIL" ]; then
  info "Admin email: $ADMIN_EMAIL"
fi
echo ""
