#!/usr/bin/env bash
# ============================================================================
#  neuralbrew - One-command local LLM setup for Apple Silicon
# ============================================================================
#  curl -fsSL https://raw.githubusercontent.com/<user>/neuralbrew/main/install.sh | bash
# ============================================================================
set -euo pipefail

# --- Colors & Styling -------------------------------------------------------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# --- Banners ----------------------------------------------------------------
print_banner() {
  echo ""
  echo -e "${CYAN}${BOLD}"
  echo "  _   _      _ _         __ _           _   "
  echo " | \ | | ___| | | ___   / _(_) __ _  __| |  "
  echo " |  \| |/ _ \ | |/ _ \ | |_| |/ _\` |/ _\` |  "
  echo " | |\  |  __/ | | (_) ||  _| | (_| | (_| |  "
  echo " |_| \_|\___|_|_|\___/ |_| |_|\__, |\__,_|  "
  echo "                              |___/         "
  echo -e "${NC}"
  echo -e "  ${BOLD}Local LLMs on Apple Silicon - One Command${NC}"
  echo -e "  ${YELLOW}v1.0.0${NC}  •  https://github.com/neuralbrew"
  echo ""
}

print_step() {
  echo -e "\n${GREEN}${BOLD}▶ $1${NC}"
  echo -e "${CYAN}$(printf '─%.0s' {1..60})${NC}"
}

print_warn() {
  echo -e "${YELLOW}⚠  $1${NC}"
}

print_error() {
  echo -e "${RED}✖ $1${NC}" >&2
}

print_ok() {
  echo -e "${GREEN}✓ $1${NC}"
}

print_info() {
  echo -e "  ${BOLD}$1${NC}"
}

# --- System Detection -------------------------------------------------------
detect_system() {
  print_step "Detecting your system"

  # Check macOS
  if [[ "$(uname)" != "Darwin" ]]; then
    print_error "neuralbrew requires macOS. This script only works on Apple Silicon Macs."
    exit 1
  fi

  # Check Apple Silicon
  CHIP=$(uname -m)
  if [[ "$CHIP" != "arm64" ]]; then
    print_error "neuralbrew requires Apple Silicon (M1/M2/M3/M4). Found: $CHIP"
    exit 1
  fi

  # Get chip details
  CHIP_NAME=$(sysctl -n machdep.cpu.brand_string 2>/dev/null || echo "Apple Silicon")
  RAM_GB=$(($(sysctl -n hw.memsize 2>/dev/null) / 1073741824))
  MACOS_VER=$(sw_vers -productVersion)

  print_info "Chip:    $CHIP_NAME"
  print_info "RAM:     ${RAM_GB}GB"
  print_info "macOS:   $MACOS_VER"
  print_info "Arch:    $CHIP"

  # Determine tier
  if [[ $RAM_GB -le 8 ]]; then
    TIER="lite"
    TIER_LABEL="Lite (8GB)"
  elif [[ $RAM_GB -le 16 ]]; then
    TIER="standard"
    TIER_LABEL="Standard (16GB)"
  elif [[ $RAM_GB -le 32 ]]; then
    TIER="pro"
    TIER_LABEL="Pro (24-32GB)"
  else
    TIER="ultra"
    TIER_LABEL="Ultra (64GB+)"
  fi

  print_info "Tier:    $TIER_LABEL"
}

# --- Pre-flight Checks ------------------------------------------------------
preflight() {
  print_step "Running pre-flight checks"

  # Check Homebrew
  if command -v brew &>/dev/null; then
    print_ok "Homebrew found: $(brew --version | head -1)"
  else
    print_info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)"
    print_ok "Homebrew installed"
  fi

  # Ensure brew path is in PATH
  if [[ -f /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true
  fi
}

# --- Install Core Tools -----------------------------------------------------
install_core_tools() {
  print_step "Installing core tools"

  # Ollama (primary LLM runtime)
  if command -v ollama &>/dev/null; then
    print_ok "Ollama already installed: $(ollama --version 2>/dev/null || echo 'installed')"
  else
    print_info "Installing Ollama..."
    brew install --cask ollama
    print_ok "Ollama installed"
  fi

  # Start Ollama service
  if ! pgrep -x ollama &>/dev/null; then
    print_info "Starting Ollama service..."
    launchctl setenv PATH "/opt/homebrew/bin:/usr/local/bin:$PATH"
    brew services start ollama 2>/dev/null || ollama serve &>/dev/null &
    sleep 2
    print_ok "Ollama service started"
  else
    print_ok "Ollama is already running"
  fi

  # LM Studio (optional GUI)
  if [[ "$INSTALL_GUI" == "true" ]]; then
    if [[ -d "/Applications/LM Studio.app" ]]; then
      print_ok "LM Studio already installed"
    else
      print_info "Installing LM Studio (GUI)..."
      brew install --cask lm-studio
      print_ok "LM Studio installed"
    fi
  fi

  # Python & MLX (for advanced users)
  if [[ "$INSTALL_MLX" == "true" ]]; then
    if ! command -v python3 &>/dev/null || ! python3 -c "import mlx" &>/dev/null; then
      print_info "Installing Python + MLX..."
      brew install python3
      pip3 install mlx-lm mlx --quiet
      print_ok "MLX installed"
    else
      print_ok "MLX already installed"
    fi
  fi

  # CLI utilities
  print_info "Installing CLI utilities..."
  brew install jq 2>/dev/null || true
  brew install fzf 2>/dev/null || true
  print_ok "CLI utilities installed"
}

# --- Pull Recommended Models ------------------------------------------------
pull_models() {
  print_step "Pulling recommended models for your $TIER_LABEL tier"

  local models=()

  case "$TIER" in
    lite)
      # 8GB: tiny models only
      models=(
        "llama3.2:1b"
        "qwen2.5:1.5b"
        "phi3:mini"
      )
      print_warn "8GB RAM detected — only small models (1B-3B) recommended"
      print_info "You can still try 7B Q4 models, but expect slower performance"
      ;;
    standard)
      # 16GB: 7B-8B models
      models=(
        "llama3.2:3b"
        "llama3.1:8b"
        "qwen2.5:7b"
        "mistral:7b"
      )
      ;;
    pro)
      # 24-32GB: 14B models
      models=(
        "llama3.1:8b"
        "qwen2.5:14b"
        "qwen2.5-coder:14b"
        "mistral-nemo:12b"
      )
      ;;
    ultra)
      # 64GB+: 70B models
      models=(
        "llama3.1:8b"
        "qwen2.5:14b"
        "llama3.1:70b"
        "mixtral:8x7b"
      )
      ;;
  esac

  for model in "${models[@]}"; do
    if ollama list 2>/dev/null | grep -q "$model"; then
      print_ok "$model already pulled"
    else
      print_info "Pulling $model ..."
      ollama pull "$model"
      print_ok "$model ready"
    fi
  done
}

# --- Configuration ----------------------------------------------------------
configure_ollama() {
  print_step "Configuring Ollama for optimal performance"

  # Set optimal num_parallel based on tier
  local num_ctx="4096"
  local num_parallel="1"

  case "$TIER" in
    lite)
      num_ctx="2048"
      ;;
    standard)
      num_ctx="4096"
      ;;
    pro)
      num_ctx="8192"
      num_parallel="2"
      ;;
    ultra)
      num_ctx="8192"
      num_parallel="4"
      ;;
  esac

  # Create launchd plist for persistent config
  local plist_path="$HOME/Library/LaunchAgents/com.ollama.config.plist"
  cat > "$plist_path" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.ollama.config</string>
    <key>EnvironmentVariables</key>
    <dict>
        <key>OLLAMA_NUM_PARALLEL</key>
        <string>${num_parallel}</string>
        <key>OLLAMA_MAX_LOADED_MODELS</key>
        <string>1</string>
    </dict>
</dict>
</plist>
PLIST

  print_info "Context window: $num_ctx tokens"
  print_info "Parallel requests: $num_parallel"
  print_ok "Ollama configured"
}

# --- Shell Integration ------------------------------------------------------
setup_shell_integration() {
  print_step "Setting up shell integration"

  local shell_rc=""
  if [[ -n "${ZSH_VERSION:-}" ]] || [[ "$SHELL" == *"zsh"* ]]; then
    shell_rc="$HOME/.zshrc"
  elif [[ -n "${BASH_VERSION:-}" ]]; then
    shell_rc="$HOME/.bash_profile"
  fi

  if [[ -n "$shell_rc" ]] && [[ -f "$shell_rc" ]]; then
    # Add neuralbrew aliases
    local marker="# >>> neuralbrew aliases >>>"
    if ! grep -q "$marker" "$shell_rc" 2>/dev/null; then
      cat >> "$shell_rc" <<'ALIASES'

# >>> neuralbrew aliases >>>
alias nb='neuralbrew_chat'
alias nb-status='ollama list && echo "" && ollama ps'
alias nb-pull='ollama pull'
alias nb-run='ollama run'
alias nb-stop='ollama stop'
alias nb-serve='ollama serve'
alias nb-bench='python3 -c "
import time, subprocess
model = \"${1:-llama3.2:3b}\"
print(f\"Benchmarking {model}...\")
start = time.time()
result = subprocess.run([\"ollama\", \"run\", model, \"Write exactly 50 words about artificial intelligence.\"], capture_output=True, text=True)
elapsed = time.time() - start
words = len(result.stdout.split())
print(f\"Generated {words} words in {elapsed:.1f}s ({words/elapsed:.1f} words/sec)\")
"'
neuralbrew_chat() {
  local model="${1:-}"
  if [[ -z "$model" ]]; then
    model=$(ollama list --format json 2>/dev/null | jq -r '.[].name' | fzf --prompt="Select model: " --height 40%)
  fi
  if [[ -n "$model" ]]; then
    ollama run "$model"
  else
    echo "No model selected"
  fi
}
# <<< neuralbrew aliases <<<
ALIASES
      print_ok "Shell aliases added to $shell_rc"
      print_info "Run 'source $shell_rc' or restart your terminal to activate"
    else
      print_ok "Shell aliases already configured"
    fi
  fi
}

# --- Create Examples --------------------------------------------------------
create_examples() {
  print_step "Creating example projects"

  local examples_dir="$HOME/neuralbrew-examples"
  mkdir -p "$examples_dir"

  # Python example
  cat > "$examples_dir/chat_python.py" <<'PYEOF'
#!/usr/bin/env python3
"""Chat with a local LLM using Ollama's REST API."""
import requests, sys

MODEL = sys.argv[1] if len(sys.argv) > 1 else "llama3.2:3b"
BASE = "http://localhost:11434"

def chat(prompt: str) -> str:
    resp = requests.post(f"{BASE}/api/generate", json={
        "model": MODEL,
        "prompt": prompt,
        "stream": False,
    })
    return resp.json()["response"]

if __name__ == "__main__":
    print(f"Model: {MODEL}")
    print("Type 'quit' to exit\n")
    while True:
        prompt = input("You: ")
        if prompt.lower() in ("quit", "exit", "q"):
            break
        print(f"\n{MODEL}: {chat(prompt)}\n")
PYEOF

  # Node.js example
  cat > "$examples_dir/chat_node.js" <<'JSEOF'
#!/usr/bin/env node
/** Chat with a local LLM using Ollama's REST API. */
const MODEL = process.argv[2] || "llama3.2:3b";
const BASE = "http://localhost:11434";

async function chat(prompt) {
  const res = await fetch(`${BASE}/api/generate`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ model: MODEL, prompt, stream: false }),
  });
  const data = await res.json();
  return data.response;
}

console.log(`Model: ${MODEL}`);
console.log("Type 'quit' to exit\n");

const readline = require("readline").createInterface({
  input: process.stdin,
  output: process.stdout,
});

function ask() {
  readline.question("You: ", async (prompt) => {
    if (["quit", "exit", "q"].includes(prompt.toLowerCase())) {
      readline.close();
      return;
    }
    const reply = await chat(prompt);
    console.log(`\n${MODEL}: ${reply}\n`);
    ask();
  });
}
ask();
JSEOF

  # cURL example (no dependencies)
  cat > "$examples_dir/chat_curl.sh" <<'SHEOF'
#!/usr/bin/env bash
# Chat with a local LLM using only curl
MODEL="${1:-llama3.2:3b}"
echo "Model: $MODEL"
echo "Type 'quit' to exit"
echo ""
while true; do
  read -rp "You: " prompt
  [[ "$prompt" =~ ^(quit|exit|q)$ ]] && break
  echo ""
  curl -s http://localhost:11434/api/generate \
    -d "{\"model\":\"$MODEL\",\"prompt\":\"$prompt\",\"stream\":false}" \
    | jq -r '.response'
  echo ""
done
SHEOF

  chmod +x "$examples_dir"/*.py "$examples_dir"/*.js "$examples_dir"/*.sh 2>/dev/null || true
  print_ok "Examples created at $examples_dir"
}

# --- Health Check -----------------------------------------------------------
health_check() {
  print_step "Running health check"

  # Check Ollama API
  if curl -sf http://localhost:11434/api/tags &>/dev/null; then
    print_ok "Ollama API is responding"
  else
    print_warn "Ollama API not responding yet — starting service..."
    ollama serve &>/dev/null &
    sleep 3
  fi

  # Quick inference test
  print_info "Running quick inference test..."
  local test_model
  test_model=$(ollama list --format json 2>/dev/null | jq -r '.[0].name' 2>/dev/null || echo "")

  if [[ -n "$test_model" ]]; then
    local start_time=$(date +%s)
    ollama run "$test_model" "Say hello in exactly 3 words." &>/dev/null
    local elapsed=$(( $(date +%s) - start_time ))
    print_ok "Inference test passed (${elapsed}s)"
  else
    print_warn "No models pulled yet — run 'ollama pull llama3.2:3b' to get started"
  fi
}

# --- Summary ----------------------------------------------------------------
print_summary() {
  echo ""
  echo -e "${CYAN}$(printf '═%.0s' {1..60})${NC}"
  echo -e "${GREEN}${BOLD}  🎉 neuralbrew setup complete!${NC}"
  echo -e "${CYAN}$(printf '═%.0s' {1..60})${NC}"
  echo ""
  echo -e "  ${BOLD}Quick Start:${NC}"
  echo -e "    ${CYAN}ollama list${NC}          — See installed models"
  echo -e "    ${CYAN}ollama run <model>${NC}   — Chat with a model"
  echo -e "    ${CYAN}nb${NC}                   — Interactive model picker (after shell reload)"
  echo -e "    ${CYAN}nb-bench${NC}             — Run a speed benchmark"
  echo ""
  echo -e "  ${BOLD}Examples:${NC}"
  echo -e "    ${CYAN}~/neuralbrew-examples/chat_python.py${NC}"
  echo -e "    ${CYAN}~/neuralbrew-examples/chat_node.js${NC}"
  echo -e "    ${CYAN}~/neuralbrew-examples/chat_curl.sh${NC}"
  echo ""
  echo -e "  ${BOLD}Docs:${NC}"
  echo -e "    ${CYAN}https://github.com/neuralbrew/neuralbrew${NC}"
  echo ""
}

# --- Main -------------------------------------------------------------------
main() {
  print_banner

  # Parse flags
  INSTALL_GUI="false"
  INSTALL_MLX="false"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --gui)       INSTALL_GUI="true"; shift ;;
      --mlx)       INSTALL_MLX="true"; shift ;;
      --all)       INSTALL_GUI="true"; INSTALL_MLX="true"; shift ;;
      --help|-h)
        echo "Usage: curl -fsSL <url> | bash [OPTIONS]"
        echo ""
        echo "Options:"
        echo "  --gui      Install LM Studio GUI"
        echo "  --mlx      Install Python MLX framework"
        echo "  --all      Install everything"
        echo "  --help     Show this help"
        exit 0
        ;;
      *)
        print_error "Unknown flag: $1"
        exit 1
        ;;
    esac
  done

  detect_system
  preflight
  install_core_tools
  pull_models
  configure_ollama
  setup_shell_integration
  create_examples
  health_check
  print_summary
}

main "$@"
