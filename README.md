# 🔧 Termux AI Tools

Complete system tuning, security scanning, and AI integration for Termux on Android.

## 📱 Device Support
- Realme C63 (RMX3939) | Android 15 | Termux (aarch64)

## 🛠️ Tools

### System
| Tool | Description |
|---|---|
| `system-tune.sh` | Full system tuning (Storage, RAM, CPU, Network) |
| `security-scan.sh` | GitHub token leak scanner + SSH checker |
| `speed-boost.sh` | Kill bloat, free RAM, optimize |

### AI (llama.cpp)
| Tool | Description |
|---|---|
| `aiserver.sh` | OpenAI-compatible API server (:8081) |
| `aichat.sh` | Chat wrapper for local GGUF models |
| `run-model.py` | Python runner for GGUF models |

### SMS AI Agent
| Tool | Description |
|---|---|
| `sms-agent.sh` | SMS AI Agent launcher |
| `sms-agent-web.py` | Lightweight Web UI (:8082) |

### Dashboard
| Tool | Description |
|---|---|
| `ai-dashboard.sh` | AI Dashboard v2 |
| `dashboard.sh` | System status panel |

## 🚀 Quick Start
```bash
bash system-tune.sh      # System tuning
bash security-scan.sh    # Security check
bash aiserver.sh fast    # Start AI server
```

## 📦 Models
- `nomic-embed` (81M) - Embeddings
- `qwen2.5-0.5b` (646M) - Fast chat
- `qwen2.5-coder-7b` (4.5G) - Best quality
