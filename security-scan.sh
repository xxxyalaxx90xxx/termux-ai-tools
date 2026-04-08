#!/data/data/com.termux/files/usr/bin/bash
# Security Scan Script for Termux/Android
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}=== SECURITY SCAN ===${NC}"
echo -e "${YELLOW}Realme C63 (RMX3939)${NC}"
echo ""

# Token scan
echo -e "${YELLOW}[1] GitHub Tokens${NC}"
TOKENS=$(grep -rn "ghp_[A-Za-z0-9]\{36\}\|github_pat_[A-Za-z0-9_]\{50\}\|gho_[A-Za-z0-9]\{36\}" ~/ --include="*.sh" --include="*.py" --include="*.json" --include="*.env" 2>/dev/null | grep -v ".git/" | grep -v "hosts.yml" | grep -v "re.compile" | grep -v "checkpoints/" | grep -v ".gemini/tmp/" | wc -l)
if [ "$TOKENS" -gt 0 ]; then
    echo -e "  ${RED}  ⚠️ $TOKENS token leaks found!${NC}"
    grep -rn "ghp_[A-Za-z0-9]\{36\}\|github_pat_" ~/ --include="*.sh" --include="*.py" --include="*.json" --include="*.env" 2>/dev/null | grep -v ".git/" | grep -v "hosts.yml" | grep -v "re.compile" | grep -v "checkpoints/" | grep -v ".gemini/tmp/"
else
    echo -e "  ${GREEN}  ✅ No token leaks${NC}"
fi
echo ""

# SSH keys
echo -e "${YELLOW}[2] SSH Keys${NC}"
if [ -f ~/.ssh/id_ed25519 ] || [ -f ~/.ssh/id_rsa ]; then
    echo -e "  ${GREEN}  ✅ SSH key exists${NC}"
    ssh-keygen -lf ~/.ssh/id_ed25519.pub 2>/dev/null | sed 's/^/    /' || ssh-keygen -lf ~/.ssh/id_rsa.pub 2>/dev/null | sed 's/^/    /'
else
    echo -e "  ${YELLOW}  ⚠️ No SSH key${NC}"
fi
echo ""

# File permissions
echo -e "${YELLOW}[3] File Permissions${NC}"
ISSUES=0
for f in ~/.bashrc ~/.zshrc ~/.bash_history ~/.zsh_history; do
    if [ -f "$f" ]; then
        PERMS=$(stat -c %a "$f" 2>/dev/null)
        if [ "$PERMS" != "600" ]; then
            echo -e "  ${YELLOW}  ⚠️ $f: $PERMS (should be 600)${NC}"
            ISSUES=$((ISSUES+1))
        fi
    fi
done
[ "$ISSUES" -eq 0 ] && echo -e "  ${GREEN}  ✅ Permissions OK${NC}"
echo ""

# Listening services
echo -e "${YELLOW}[4] Network Services${NC}"
PORTS=$(ss -tlnp 2>/dev/null | wc -l)
if [ "$PORTS" -gt 1 ]; then
    echo -e "  ${YELLOW}  ⚠️ $PORTS listening services${NC}"
    ss -tlnp 2>/dev/null
else
    echo -e "  ${GREEN}  ✅ No open ports${NC}"
fi
echo ""

# .env files
echo -e "${YELLOW}[5] Environment Files${NC}"
find ~/ -maxdepth 3 -name ".env" -o -name "*.env" 2>/dev/null | grep -v ".git/" | while read f; do
    PERM=$(stat -c %a "$f" 2>/dev/null)
    if [ "$PERM" = "600" ]; then
        echo "  📄 $f ✅"
    else
        echo "  📄 $f (perms: $PERM)"
    fi
done
echo ""

# Summary
echo -e "${GREEN}=== SCAN COMPLETE ===${NC}"
echo -e "${YELLOW}Run: security-scan${NC}"
