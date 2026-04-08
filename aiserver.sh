#!/data/data/com.termux/files/usr/bin/bash
# AI Server - OpenAI-compatible API server for local models
# Usage: aiserver [7b|fast]
# Access: http://127.0.0.1:8081

MODEL="${1:-fast}"

case "$MODEL" in
    7b|full)
        MODEL_PATH="$HOME/models/qwen2.5-coder-7b/qwen2.5-coder-7b-instruct-q4_k_m.gguf"
        CTX=4096
        ;;
    fast|0.5b)
        MODEL_PATH="$HOME/models/qwen2.5-0.5b/planner-codey.gguf"
        CTX=2048
        ;;
    *)
        echo "Usage: aiserver [7b|fast]"
        exit 1
        ;;
esac

echo "🚀 Starting AI Server on http://127.0.0.1:8081"
echo "   Model: $(basename $MODEL_PATH)"
echo "   API: OpenAI-compatible"
echo ""
echo "   Test: curl http://127.0.0.1:8081/v1/chat/completions"
echo "   Stop: Ctrl+C"
echo ""

llama-server \
    --model "$MODEL_PATH" \
    --ctx-size "$CTX" \
    --port 8081 \
    --host 127.0.0.1 \
    --threads 4 \
    --n-predict 512
