#!/data/data/com.termux/files/usr/bin/bash
# Quick status dashboard for Termux
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${CYAN}╔══════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║  📱 TERMUX DASHBOARD - Realme C63       ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════╝${NC}"
echo ""

# System
echo -e "${YELLOW}SYSTEM${NC}"
echo "  OS:      Android $(getprop ro.build.version.release 2>/dev/null)"
echo "  Chip:    $(getprop ro.board.platform 2>/dev/null)"
echo "  Kernel:  $(uname -r | cut -d' ' -f1)"
echo ""

# Resources
echo -e "${YELLOW}RESOURCES${NC}"
echo "  Storage:  $(df -h /data 2>/dev/null | tail -1 | awk '{print $4 " free / " $2}')"
echo "  RAM:      $(free -h 2>/dev/null | head -2 | tail -1 | awk '{print $7 " available / " $2}')"
echo "  Swap:     $(cat /proc/swaps 2>/dev/null | tail -1 | awk '{print $4}' || echo 'none')"
echo ""

# Network
echo -e "${YELLOW}NETWORK${NC}"
echo "  IP:       $(ip addr show wlan0 2>/dev/null | grep 'inet ' | awk '{print $2}' || echo 'N/A')"
echo "  DNS 1:    $(getprop net.dns1 2>/dev/null || echo 'N/A')"
echo ""

# Security
echo -e "${YELLOW}SECURITY${NC}"
if [ -f ~/.ssh/id_ed25519 ]; then
    echo -e "  SSH Key:  ${GREEN}✅ Ed25519${NC}"
else
    echo -e "  SSH Key:  ${RED}❌ Missing${NC}"
fi
TOKEN_LEAKS=$(grep -rn "ghp_[A-Za-z0-9]\{36\}" ~/ --include="*.sh" --include="*.py" --include="*.json" --include="*.env" 2>/dev/null | grep -v ".git/" | grep -v "hosts.yml" | grep -v "re.compile" | grep -v "checkpoints/" | grep -v ".gemini/tmp/" | wc -l)
if [ "$TOKEN_LEAKS" -eq 0 ]; then
    echo -e "  Tokens:   ${GREEN}✅ Clean${NC}"
else
    echo -e "  Tokens:   ${RED}⚠️ $TOKEN_LEAKS leaks${NC}"
fi
echo ""

# Services
echo -e "${YELLOW}SERVICES${NC}"
echo "  Qwen:     $(pgrep -f "qwen" 2>/dev/null | wc -l) processes"
echo "  Gemini:   $(pgrep -f "gemini" 2>/dev/null | wc -l) processes"
echo "  Claude:   $(pgrep -f "claude" 2>/dev/null | wc -l) processes"
echo ""

# AI Models
echo -e "${YELLOW}AI MODELS${NC}"
du -sh ~/models/* 2>/dev/null | while read size path; do
    echo "  $(basename $path): $size"
done
echo ""

# Last tune
echo -e "${YELLOW}LAST TUNE${NC}"
if [ -f ~/.termux/boot.log ]; then
    tail -3 ~/.termux/boot.log | sed 's/^/  /'
fi
echo ""
echo -e "${CYAN}Commands: tune | secscan | speedup | dashboard${NC}"
