#!/data/data/com.termux/files/usr/bin/bash
# SMS AI Agent Launcher
# Usage: sms-agent [web|tui|test|status]

cd "$HOME/sms-ai-agent" || exit 1

export SMS_AGENT_CONFIG_DIR="$HOME/sms-ai-agent"

MODE="${1:-status}"

case "$MODE" in
    web)
        echo "🚀 Starting SMS AI Agent Web UI on :8082..."
        python3 main.py --web
        ;;
    tui)
        echo "📱 Starting SMS AI Agent Terminal UI..."
        python3 main.py --tui
        ;;
    test)
        echo "🧪 Testing SMS AI Agent..."
        python3 main.py --test "${2:-Hello, respond briefly}"
        ;;
    status)
        echo "═══ SMS AI Agent Status ═══"
        echo ""
        python3 -c "
import os, sys
sys.path.insert(0, '.')
os.environ['SMS_AGENT_CONFIG_DIR'] = os.path.expanduser('~/sms-ai-agent')
from core.config import load_config
cfg = load_config()
print(f'  Provider:  {cfg.llm.provider}')
print(f'  Model:     {cfg.llm.model}')
mp = cfg.llm.extra_params.get('model_path', 'N/A')
print(f'  Model:     {mp}')
print(f'  Temp:      {cfg.llm.temperature}')
print(f'  Port:      {cfg.ui.web_port}')
print(f'  Auto-reply: {cfg.sms.auto_reply_enabled}')
print(f'  AI mode:   {cfg.sms.ai_mode_enabled}')
" 2>&1
        ;;
    *)
        echo "Usage: sms-agent [web|tui|test|status]"
        ;;
esac
