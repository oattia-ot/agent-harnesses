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
    read -rp "$(echo -e "${CYAN}Choose [1/2/3]: ${RESET}")" incomplete_choice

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
read -rp "$(echo -e "${CYAN}Choose [1/2/3]: ${RESET}")" choice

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
    read -rp "$(echo -e "${CYAN}Choose [a/b/c]: ${RESET}")" local_choice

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

    safe_name=$(echo "${provider_label}-${model_id}" | tr ':/' '-' | tr -cd '[:alnum:]-_')

    MODEL_BLOCK=$(cat <<EOF

# Added by deerflow-docker-labs start script
models:
  - name: ${safe_name}
    display_name: ${provider_label} ${model_id}
    use: langchain_openai:ChatOpenAI
    model: ${model_id}
    base_url: ${base_url}
    api_key: ${api_key}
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
# Admin account (optional — credentials stored in .env)
# DeerFlow does not auto-create admin from env. We call the initialize API
# after the stack is up if ADMIN_EMAIL + ADMIN_PASSWORD are set.
# ---------------------------------------------------------------------------
echo ""
title "Admin account (first-boot setup)"
echo ""
info "DeerFlow creates the first admin via POST /api/v1/auth/initialize"
info "(only when no admin exists yet). Credentials are stored in .env."
echo ""

# Load existing values if present
ADMIN_EMAIL=$(grep -E '^ADMIN_EMAIL=' .env 2>/dev/null | cut -d= -f2- | tr -d '"' || true)
ADMIN_PASSWORD=$(grep -E '^ADMIN_PASSWORD=' .env 2>/dev/null | cut -d= -f2- | tr -d '"' || true)

if [ -z "$ADMIN_EMAIL" ] || [ -z "$ADMIN_PASSWORD" ]; then
  echo "  ${BOLD}1)${RESET} Set admin email + password now (saved to .env, used after start)"
  echo "  ${BOLD}2)${RESET} Skip — create the admin later in the browser at /setup"
  echo ""
  read -rp "$(echo -e "${CYAN}Choose [1/2]: ${RESET}")" admin_choice

  if [[ "$admin_choice" == "1" ]]; then
    read -rp "$(echo -e "${CYAN}Admin email: ${RESET}")" ADMIN_EMAIL
    read -rsp "$(echo -e "${CYAN}Admin password (min 8 chars, will not echo): ${RESET}")" ADMIN_PASSWORD
    echo ""

    # Basic validation
    if [ ${#ADMIN_PASSWORD} -lt 8 ]; then
      warn "Password is shorter than 8 characters. DeerFlow will reject it."
      warn "You can still continue and create the admin later at /setup."
    fi

    # Persist to .env
    if grep -q "^ADMIN_EMAIL=" .env 2>/dev/null; then
      sed -i.bak "s|^ADMIN_EMAIL=.*|ADMIN_EMAIL=$ADMIN_EMAIL|" .env
    else
      echo "ADMIN_EMAIL=$ADMIN_EMAIL" >> .env
    fi
    if grep -q "^ADMIN_PASSWORD=" .env 2>/dev/null; then
      sed -i.bak "s|^ADMIN_PASSWORD=.*|ADMIN_PASSWORD=$ADMIN_PASSWORD|" .env
    else
      echo "ADMIN_PASSWORD=$ADMIN_PASSWORD" >> .env
    fi
    success "Admin credentials saved to .env"
  else
    info "Skipping automatic admin creation. Visit /setup after the stack starts."
    ADMIN_EMAIL=""
    ADMIN_PASSWORD=""
  fi
else
  success "Using existing ADMIN_EMAIL / ADMIN_PASSWORD from .env"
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
  read -rp "$(echo -e "${CYAN}Choose [1/2]: ${RESET}")" port_choice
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

info "Running make docker-init..."
make docker-init || warn "docker-init had issues; continuing..."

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

  # Wait up to ~90s for the initialize endpoint to respond
  ready=0
  for i in $(seq 1 30); do
    if curl -sf -o /dev/null -w "%{http_code}" "$BASE_URL/api/v1/auth/setup-status" 2>/dev/null | grep -qE '200|429'; then
      ready=1
      break
    fi
    sleep 3
  done

  if [ "$ready" -eq 1 ]; then
    # Call initialize
    resp=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/api/v1/auth/initialize" \
      -H "Content-Type: application/json" \
      -d "{\"email\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\"}" 2>/dev/null || true)
    http_code=$(echo "$resp" | tail -n1)
    body=$(echo "$resp" | sed '$d')

    case "$http_code" in
      201)
        success "Admin account created: $ADMIN_EMAIL"
        info "You can now log in at $BASE_URL"
        ;;
      409)
        warn "An admin account already exists. Skipping creation."
        info "Log in at $BASE_URL with your existing credentials."
        ;;
      400|422)
        warn "Admin creation rejected (HTTP $http_code). Response:"
        echo "$body"
        warn "Password may be too weak or email invalid. Create the admin at $BASE_URL/setup"
        ;;
      *)
        warn "Could not create admin (HTTP ${http_code:-unknown})."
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
