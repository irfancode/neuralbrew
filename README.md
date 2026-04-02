<div align="center">

# 🧠 neuralbrew

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![macOS](https://img.shields.io/badge/macOS-Apple%20Silicon-black?logo=apple&logoColor=white)](https://github.com/neuralbrew/neuralbrew)
[![Ollama](https://img.shields.io/badge/Powered%20by-Ollama-7c3aed)](https://ollama.ai)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)
[![Stars](https://img.shields.io/github/stars/neuralbrew/neuralbrew?style=social)](https://github.com/neuralbrew/neuralbrew)

### One command. Zero cloud. Infinite intelligence.

**The fastest way to run local LLMs on any Apple Silicon Mac.**

```bash
curl -fsSL https://raw.githubusercontent.com/neuralbrew/neuralbrew/main/install.sh | bash
```

</div>

---

## 🚀 Quick Start

```bash
# Basic install (Ollama + recommended models for your chip)
curl -fsSL https://raw.githubusercontent.com/neuralbrew/neuralbrew/main/install.sh | bash

# With GUI (LM Studio)
curl -fsSL https://raw.githubusercontent.com/neuralbrew/neuralbrew/main/install.sh | bash -s -- --gui

# With Python MLX framework
curl -fsSL https://raw.githubusercontent.com/neuralbrew/neuralbrew/main/install.sh | bash -s -- --mlx

# Everything
curl -fsSL https://raw.githubusercontent.com/neuralbrew/neuralbrew/main/install.sh | bash -s -- --all
```

That's it. In 3-5 minutes you'll have a fully configured local LLM environment.

---

## ✨ What You Get

| Feature | Description |
|---|---|
| **Auto-Detection** | Detects your chip (M1/M2/M3/M4) and RAM, picks optimal models |
| **Smart Tiering** | 4 tiers: Lite (8GB), Standard (16GB), Pro (24-32GB), Ultra (64GB+) |
| **Ollama** | Industry-standard local LLM runtime, auto-installed |
| **LM Studio** | Beautiful GUI (optional) for visual model management |
| **MLX** | Apple's ML framework for advanced Python workflows |
| **Shell Aliases** | `nb`, `nb-status`, `nb-bench` — instant productivity |
| **Examples** | Ready-to-run Python, Node.js, and cURL chat clients |
| **Health Check** | Validates everything works with a real inference test |

---

## 📊 Hardware Tier Guide

neuralbrew automatically detects your hardware and recommends the right models:

| Tier | RAM | Chip Examples | Recommended Models | Expected Speed |
|---|---|---|---|---|
| **Lite** | 8GB | M1 Air, M2 Air | Llama 3.2 1B, Qwen 2.5 1.5B | ~30 tok/s |
| **Standard** | 16GB | M1/M2/M3 Pro | Llama 3.1 8B, Mistral 7B | ~20 tok/s |
| **Pro** | 24-32GB | M1/M2/M3 Max | Qwen 2.5 14B, Mistral NeMo 12B | ~15 tok/s |
| **Ultra** | 64GB+ | M2/M3 Ultra, Studio | Llama 3.1 70B, Mixtral 8x7B | ~8 tok/s |

---

## 🍎 MacBook Air M1 Base Model (8GB) — Honest Assessment

### ✅ Pros

| Advantage | Detail |
|---|---|
| **Unified Memory Architecture** | All 8GB is shared between CPU and GPU — no VRAM bottleneck like discrete GPUs |
| **Silent Operation** | Fanless design means zero noise, even during sustained inference |
| **Battery Efficient** | Runs LLMs on battery with minimal drain (~15-20W vs 200W+ on desktop GPUs) |
| **Incredible Value** | The cheapest entry point into local AI (~$300-400 used in 2026) |
| **1B-3B Models Run Great** | Llama 3.2 1B, Qwen 2.5 1.5B, Phi-3 Mini all run at 25-35 tok/s |
| **7B Models Possible** | Q4-quantized 7B models *do* run — expect 8-12 tok/s with limited context |
| **Portable AI** | Take local AI anywhere — coffee shops, flights, anywhere |
| **Privacy-First** | Zero data leaves your machine. Perfect for sensitive documents |
| **Great for Learning** | Perfect sandbox for understanding prompts, RAG, and model behavior |
| **Always On** | No API keys, no rate limits, no subscription fees, no internet needed |

### ❌ Cons

| Limitation | Impact | Workaround |
|---|---|---|
| **Only 8GB RAM** | Can't run 14B+ models comfortably | Stick to 1B-7B quantized models |
| **Thermal Throttling** | Fanless design means sustained loads slow down | Take breaks; use cooling pad for long sessions |
| **Limited Context Window** | 7B models max out at ~2K context on 8GB | Use Q3 quantization or smaller models |
| **No Multimodal** | Vision models (LLaVA) struggle with 8GB | Use text-only models |
| **Slow on Large Prompts** | Long system prompts eat into available RAM | Keep prompts concise; use summarization |
| **Single Model Only** | Can't run multiple models simultaneously | Switch models as needed with `nb` alias |
| **68 GB/s Bandwidth** | Slowest memory bandwidth in Apple Silicon lineup | Still faster than most PC setups for small models |
| **No Neural Engine Offload** | M1 Neural Engine (11 TOPS) is underutilized by most tools | MLX framework can leverage it better |
| **Swap Pressure** | Heavy models cause SSD swap, reducing lifespan | Monitor memory with `sudo purge` and close other apps |

### 🎯 Best Use Cases for M1 Air 8GB

- **Coding assistant** — Llama 3.2 3B or Qwen 2.5 1.5B for code completion
- **Chat & brainstorming** — Phi-3 Mini for conversational AI
- **Document summarization** — Small models excel at extractive tasks
- **Learning & experimentation** — Perfect for understanding how LLMs work
- **Privacy-sensitive tasks** — Process sensitive documents offline

### 🚫 Not Recommended For

- Running 30B+ models (impossible on 8GB)
- Production API serving
- Fine-tuning or training
- Heavy multimodal workloads
- Concurrent multi-model setups

---

## 🛠 After Installation

### Shell Aliases (auto-configured)

```bash
nb              # Interactive model picker (fuzzy search)
nb-status       # List models and check running instances
nb-pull         # Download a new model
nb-run          # Quick chat with a model
nb-stop         # Stop a running model
nb-bench        # Benchmark your setup speed
```

### Example Projects

Located at `~/neuralbrew-examples/`:

```bash
# Python chat client
python3 ~/neuralbrew-examples/chat_python.py llama3.2:3b

# Node.js chat client
node ~/neuralbrew-examples/chat_node.js llama3.2:3b

# Pure cURL (no dependencies!)
bash ~/neuralbrew-examples/chat_curl.sh llama3.2:3b
```

### API Access

Ollama exposes a REST API at `http://localhost:11434`:

```bash
# List models
curl http://localhost:11434/api/tags

# Generate text
curl http://localhost:11434/api/generate \
  -d '{"model":"llama3.2:3b","prompt":"Why is the sky blue?","stream":false}'

# Chat completions (OpenAI-compatible)
curl http://localhost:11434/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{"model":"llama3.2:3b","messages":[{"role":"user","content":"Hello!"}]}'
```

---

## 🔧 Advanced Configuration

### Environment Variables

```bash
export OLLAMA_NUM_PARALLEL=2      # Concurrent requests
export OLLAMA_MAX_LOADED_MODELS=1 # Models in memory
export OLLAMA_HOST=0.0.0.0:11434  # Network access
```

### Custom Model Recommendations

```bash
# Best coding model
ollama pull qwen2.5-coder:7b

# Best multilingual model
ollama pull mistral-nemo:12b

# Best reasoning model
ollama pull phi4:14b

# Best small model (8GB Macs)
ollama pull llama3.2:3b
```

---

## 📖 Blog Post

Read our deep-dive on running local LLMs on Apple Silicon:

→ **[Blog: The Complete Guide to Local LLMs on Apple Silicon (2026)](blog/complete-guide-2026.md)**

---

## 🤝 Contributing

We welcome contributions! See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

### Development

```bash
# Clone the repo
git clone https://github.com/neuralbrew/neuralbrew.git
cd neuralbrew

# Test the install script locally
bash install.sh

# Run with flags
bash install.sh --gui --mlx
```

---

## 📄 License

MIT License — see [LICENSE](LICENSE) for details.

---

## 🙏 Acknowledgments

- **[Ollama](https://ollama.ai)** — The backbone of local LLM inference
- **[LM Studio](https://lmstudio.ai)** — Beautiful GUI for model management
- **[Apple MLX](https://ml-explore.github.io/mlx/)** — Apple's ML framework
- **[llama.cpp](https://github.com/ggerganov/llama.cpp)** — The engine that started it all
- **[Homebrew](https://brew.sh)** — macOS package management

---

<div align="center">

**Made with ❤️ for the local AI community**

[⭐ Star this repo](https://github.com/neuralbrew/neuralbrew) · [🐛 Report Bug](https://github.com/neuralbrew/neuralbrew/issues) · [💡 Request Feature](https://github.com/neuralbrew/neuralbrew/issues)

</div>
