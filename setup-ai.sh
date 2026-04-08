#!/data/data/com.termux/files/usr/bin/bash
# ═══════════════════════════════════════════════════════
#  AI Model Setup - Install llama.cpp for GGUF inference
#  Models: qwen2.5-coder-7b, qwen2.5-0.5b, nomic-embed
# ═══════════════════════════════════════════════════════

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}=== AI Model Setup ===${NC}"
echo ""

# Check models
echo -e "${YELLOW}Checking models...${NC}"
for f in ~/models/nomic-embed/*.gguf ~/models/qwen2.5-0.5b/*.gguf ~/models/qwen2.5-coder-7b/*.gguf; do
    [ -f "$f" ] && echo "  ✅ $(basename $f)" || echo "  ❌ Missing: $f"
done
echo ""

# Install llama-cpp-python
echo -e "${YELLOW}Installing llama-cpp-python...${NC}"
echo "  This takes 5-15 minutes on your device."
echo "  Run: CMAKE_ARGS=\"-DGGML_CPU=ON\" pip install llama-cpp-python"
echo ""

# Check if already installed
if pip show llama-cpp-python &>/dev/null; then
    echo -e "${GREEN}  ✅ Already installed!${NC}"
    pip show llama-cpp-python | head -2
else
    echo "  Run: setup-ai (or run the command above)"
fi
