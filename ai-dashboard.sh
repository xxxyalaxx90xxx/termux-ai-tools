#!/data/data/com.termux/files/usr/bin/bash
# ═══════════════════════════════════════════════════════
#  AI Dashboard v2 - Realme C63 System Status
#  Shows all AI tools, local models, security status
# ═══════════════════════════════════════════════════════

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
RED='\033[0;31m'
WHITE='\033[1;37m'
NC='\033[0m'

sep() { echo -e "${CYAN}┌─────────────────────────────────────────────────────┐${NC}"; }
sep_end() { echo -e "${CYAN}└─────────────────────────────────────────────────────┘${NC}"; }
hdr() { echo -e "${CYAN}│  $1${NC}"; sep_end; }

echo -e "${WHITE}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${WHITE}║         📊 AI DASHBOARD v2                         ║${NC}"
echo -e "${WHITE}║   Realme C63 | Android 15 | Termux                 ║${NC}"
echo -e "${WHITE}╚══════════════════════════════════════════════════════╝${NC}"
echo ""

# AI TOOLS
sep
echo -e "${CYAN}│  🤖 AI TOOLS STATUS                                │${NC}"
sep_end

check() {
    local cmd="$1" name="$2" icon="$3"
    if command -v "$cmd" &>/dev/null || [[ -f "$HOME/$cmd" ]] || pgrep -f "$(basename $cmd)" &>/dev/null; then
        echo -e "  ✅ $name → ${GREEN}$(pgrep -fc "$(basename $cmd)" 2>/dev/null || echo 'ready') process(es)${NC}"
    else
        echo -e "  ❌ $name → ${RED}Nicht verfügbar${NC}"
    fi
}

check "qwen" "Qwen Code" "🟣"
check "gemini" "Gemini CLI" "🔵"
check "claude" "Claude Code" "🟠"
check "nexuscli" "NexusAI" "⚪"
check "Codey-v2" "Codey-v2" "🤖"
check "sms-ai-agent" "SMS AI Agent" "💬"
check "ai-hub.sh" "AI Hub" "🎮"
check "ai-bot.py" "AI Chatbot" "💬"

echo ""

# LOCAL AI MODELS
sep
echo -e "${CYAN}│  🧠 LOCAL AI MODELS (llama.cpp)                    │${NC}"
sep_end

if command -v llama-cli &>/dev/null; then
    echo -e "  ✅ llama.cpp → ${GREEN}$(llama-cli --version 2>&1 | head -1 | cut -d' ' -f3)${NC}"
else
    echo -e "  ❌ llama.cpp → ${RED}Nicht installiert${NC}"
fi

echo ""
echo -e "  ${YELLOW}Installed GGUF Models:${NC}"
du -sh ~/models/*/*.gguf 2>/dev/null | while read size path; do
    name=$(basename "$path")
    echo -e "    📦 $name → ${GREEN}$size${NC}"
done

# Check if AI server is running
if pgrep -f "llama-server" &>/dev/null; then
    echo -e "  🚀 AI Server → ${GREEN}Running on :8081${NC}"
else
    echo -e "  🚀 AI Server → ${YELLOW}Stopped (aiserver to start)${NC}"
fi

echo ""

# SYSTEM
sep
echo -e "${CYAN}│  📱 SYSTEM INFO                                    │${NC}"
sep_end

echo -e "  📱 Device:   ${GREEN}$(getprop ro.product.manufacturer 2>/dev/null) $(getprop ro.product.model 2>/dev/null)${NC}"
echo -e "  🤖 Android:  ${GREEN}$(getprop ro.build.version.release 2>/dev/null)${NC}"
echo -e "  ⚡ Chip:     ${GREEN}$(getprop ro.board.platform 2>/dev/null) ($(nproc) cores)${NC}"
echo ""
echo -e "  🧠 RAM:      $(free -h 2>/dev/null | head -2 | tail -1 | awk '{print $7 " available / " $2 " total"}')"
echo -e "  💾 Storage:  $(df -h /data 2>/dev/null | tail -1 | awk '{print $4 " free / " $3 " used (" $5 ")"}')"

echo ""

# SECURITY
sep
echo -e "${CYAN}│  🔐 SECURITY STATUS                                │${NC}"
sep_end

# SSH
if [ -f ~/.ssh/id_ed25519 ]; then
    echo -e "  🔑 SSH Key:  ${GREEN}✅ Ed25519 ($(ssh-keygen -lf ~/.ssh/id_ed25519.pub 2>/dev/null | awk '{print $2}'))${NC}"
else
    echo -e "  🔑 SSH Key:  ${RED}❌ Missing${NC}"
fi

# GitHub
if gh auth status &>/dev/null 2>&1; then
    echo -e "  🐙 GitHub:   ${GREEN}✅ Authenticated ($(gh api user --jq .login 2>/dev/null))${NC}"
else
    echo -e "  🐙 GitHub:   ${RED}❌ Not logged in${NC}"
fi

# Token leaks
LEAKS=$(grep -rn "ghp_[A-Za-z0-9]\{36\}" ~/ --include="*.sh" --include="*.py" --include="*.json" --include="*.env" 2>/dev/null | grep -v ".git/" | grep -v "hosts.yml" | grep -v "re.compile" | grep -v "checkpoints/" | grep -v ".gemini/tmp/" | wc -l)
if [ "$LEAKS" -eq 0 ]; then
    echo -e "  🔓 Tokens:   ${GREEN}✅ No leaks${NC}"
else
    echo -e "  🔓 Tokens:   ${RED}⚠️ $LEAKS leaks found!${NC}"
fi

echo ""

# AI ENVIRONMENT
sep
echo -e "${CYAN}│  🛠️  AI ENVIRONMENT                                 │${NC}"
sep_end

echo -e "  📦 Node.js:  ${GREEN}$(node -v 2>/dev/null)${NC}"
echo -e "  📦 Python:   ${GREEN}$(python3 --version 2>/dev/null)${NC}"
echo -e "  📦 Go:       ${GREEN}$(go version 2>/dev/null | cut -d' ' -f3)${NC}"

echo ""
echo -e "  ${YELLOW}Global AI Packages:${NC}"
npm list -g --depth=0 2>/dev/null | grep -iE "qwen|gemini|claude|continue|nexus" | sed 's/^/    📦 /'

echo ""
echo -e "  ${YELLOW}API Keys:${NC}"
for key in GROQ_API_KEY OPENROUTER_API_KEY ANTHROPIC_API_KEY OPENAI_API_KEY; do
    val="${!key}"
    if [ -n "$val" ] && [ "$val" != '${'$key'}' ]; then
        echo -e "    🔑 $key: ${GREEN}✅ Set${NC}"
    else
        echo -e "    🔑 $key: ${YELLOW}⚠️ Not set${NC}"
    fi
done

echo ""

# QUICK ACTIONS
sep
echo -e "${CYAN}│  🚀 QUICK COMMANDS                                 │${NC}"
sep_end

echo -e "  ${GREEN}tune${NC}         → System Tuning"
echo -e "  ${GREEN}secscan${NC}      → Security Scan"
echo -e "  ${GREEN}dashboard${NC}    → This Dashboard"
echo -e "  ${GREEN}speedup${NC}      → RAM Boost"
echo -e "  ${GREEN}aichat-fast${NC}  → Chat (0.5B Model)"
echo -e "  ${GREEN}aichat7b${NC}     → Chat (7B Model)"
echo -e "  ${GREEN}aiserver${NC}     → AI API Server"
echo -e "  ${GREEN}ai-hub${NC}       → AI Command Center"
echo -e "  ${GREEN}tcm${NC}          → CLI Manager"

echo ""
echo -e "${WHITE}══════════════════════════════════════════════════════${NC}"
echo -e "${WHITE}  🤖 DASHBOARD COMPLETE$(date " | %H:%M:%S")${NC}"
echo -e "${WHITE}══════════════════════════════════════════════════════${NC}"
