#!/bin/bash
# Interactive setup + start for the Pi coding agent
# Asks whether you want a cloud provider or a local model and configures it.
# Uses ANSI colors following common terminal best practices.

set -e

# ---------------------------------------------------------------------------
# Color setup (respects NO_COLOR and non-interactive terminals)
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
title "  Pi Coding Agent — Interactive Setup"
title "=========================================="
echo ""
info "Workspace is mounted at /workspace"
info "Sessions persist in the 'pi-agent-home' volume"
echo ""

# Ensure .env exists
if [ ! -f .env ]; then
  warn "No .env found. Copying from .env.example..."
  cp .env.example .env
  success "Created .env"
fi

echo ""
title "How do you want to configure the model?"
echo ""
echo "  ${BOLD}1)${RESET} Cloud provider (Anthropic, OpenAI, Google, etc.)"
echo "  ${BOLD}2)${RESET} Local model (Ollama, OMLX, vLLM, LM Studio, etc.)"
echo "  ${BOLD}3)${RESET} Skip setup and start with existing configuration"
echo ""
read -rp "$(echo -e "${CYAN}Choose [1/2/3]: ${RESET}")" choice

case "$choice" in
  1)
    echo ""
    title "--- Cloud Provider Setup ---"
    info "Supported examples: anthropic, openai, google, groq, together, etc."
    read -rp "$(echo -e "${CYAN}Provider name (default: anthropic): ${RESET}")" provider
    provider=${provider:-anthropic}

    case "$provider" in
      anthropic)
        read -rp "$(echo -e "${CYAN}ANTHROPIC_API_KEY: ${RESET}")" key
        if grep -q "^ANTHROPIC_API_KEY=" .env; then
          sed -i.bak "s|^ANTHROPIC_API_KEY=.*|ANTHROPIC_API_KEY=$key|" .env
        else
          echo "ANTHROPIC_API_KEY=$key" >> .env
        fi
        success "Anthropic API key saved to .env"
        ;;
      openai)
        read -rp "$(echo -e "${CYAN}OPENAI_API_KEY: ${RESET}")" key
        if grep -q "^OPENAI_API_KEY=" .env; then
          sed -i.bak "s|^OPENAI_API_KEY=.*|OPENAI_API_KEY=$key|" .env
        else
          echo "OPENAI_API_KEY=$key" >> .env
        fi
        success "OpenAI API key saved to .env"
        ;;
      *)
        warn "For other providers, set the corresponding *_API_KEY in .env manually."
        read -rp "Press Enter to continue..."
        ;;
    esac
    success "Cloud provider configured. Starting Pi..."
    ;;

  2)
    echo ""
    title "--- Local Model Setup ---"
    info "This creates ~/.pi/agent/models.json inside the persistent volume."
    echo ""
    echo "  ${BOLD}a)${RESET} Ollama"
    echo "  ${BOLD}b)${RESET} OMLX (Apple Silicon / MLX)"
    echo "  ${BOLD}c)${RESET} Other OpenAI-compatible endpoint"
    echo ""
    read -rp "$(echo -e "${CYAN}Choose [a/b/c]: ${RESET}")" local_choice

    case "$local_choice" in
      a|A)
        provider_name="ollama"
        default_url="http://host.docker.internal:11434/v1"
        default_model="llama3.2:3b"
        ;;
      b|B)
        provider_name="omlx"
        default_url="http://host.docker.internal:8383/v1"
        default_model="gemma-4-31B-it-oQ4e-mtp"
        ;;
      *)
        provider_name="local"
        default_url="http://host.docker.internal:8000/v1"
        default_model="your-model"
        ;;
    esac

    read -rp "$(echo -e "${CYAN}Base URL [${default_url}]: ${RESET}")" base_url
    base_url=${base_url:-$default_url}

    read -rp "$(echo -e "${CYAN}Model ID [${default_model}]: ${RESET}")" model_id
    model_id=${model_id:-$default_model}

    read -rp "$(echo -e "${CYAN}API key (dummy is fine for most local servers) [local]: ${RESET}")" api_key
    api_key=${api_key:-local}

    echo ""
    info "Writing models.json into the container volume..."

    docker compose run --rm --entrypoint "" pi bash -c "
      mkdir -p /home/node/.pi/agent
      cat > /home/node/.pi/agent/models.json << 'MODELS_EOF'
{
  \"\$schema\": \"https://pi.dev/schemas/models.schema.json\",
  \"providers\": {
    \"$provider_name\": {
      \"baseUrl\": \"$base_url\",
      \"api\": \"openai-completions\",
      \"apiKey\": \"$api_key\",
      \"models\": [
        { \"id\": \"$model_id\" }
      ]
    }
  }
}
MODELS_EOF

      cat > /home/node/.pi/agent/settings.json << 'SETTINGS_EOF'
{
  \"defaultProvider\": \"$provider_name\",
  \"defaultModel\": \"$model_id\"
}
SETTINGS_EOF

      echo 'models.json and settings.json written successfully.'
    "
    success "Local model configured. Starting Pi..."
    ;;

  *)
    info "Skipping setup. Starting with existing configuration..."
    ;;
esac

echo ""
success "Launching Pi..."
info "(Container is temporary; sessions stay in the named volume)"
echo ""

docker compose run --rm -it pi "$@"
