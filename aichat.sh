#!/data/data/com.termux/files/usr/bin/bash
# AI Chat Wrapper for llama.cpp
# Usage: aichat [7b|fast|embed]
#   aichat       -> Qwen2.5-Coder-7B (best quality)
#   aichat fast  -> Qwen2.5-0.5B (fast, less quality)
#   aichat embed -> Nomic Embed (embeddings)

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

MODEL="${1:-fast}"

case "$MODEL" in
    7b|full)
        MODEL_PATH="$HOME/models/qwen2.5-coder-7b/qwen2.5-coder-7b-instruct-q4_k_m.gguf"
        CTX=4096
        THREADS=4
        ;;
    fast|0.5b)
        MODEL_PATH="$HOME/models/qwen2.5-0.5b/planner-codey.gguf"
        CTX=2048
        THREADS=4
        ;;
    embed)
        echo -e "${YELLOW}Embedding mode not supported via llama-cli${NC}"
        exit 1
        ;;
    *)
        echo "Usage: aichat [7b|fast]"
        echo "  7b   - Qwen2.5-Coder-7B (best, slower)"
        echo "  fast - Qwen2.5-0.5B (fast, rough)"
        exit 1
        ;;
esac

if [ ! -f "$MODEL_PATH" ]; then
    echo "❌ Model not found: $MODEL_PATH"
    exit 1
fi

echo -e "${GREEN}╔══════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  🤖 AI Chat - $(basename $MODEL_PATH)${NC}"
echo -e "${GREEN}╚══════════════════════════════════════════╝${NC}"
echo -e "${YELLOW}Loading model...${NC}"
echo ""

# Interactive chat with llama-cli
llama-cli \
    --model "$MODEL_PATH" \
    --threads "$THREADS" \
    --ctx-size "$CTX" \
    --n-predict 512 \
    --temp 0.7 \
    --repeat-penalty 1.1 \
    --interactive \
    --in-prefix "\nUser: " \
    --in-suffix "\nAI: " \
    --prompt "You are a helpful AI assistant. Be concise and accurate."
