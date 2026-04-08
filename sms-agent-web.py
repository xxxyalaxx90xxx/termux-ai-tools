#!/usr/bin/env python3
"""SMS AI Agent - Lightweight Web UI (http.server only)"""
import http.server
import json
import os
import subprocess

os.chdir('/data/data/com.termux/files/home/sms-ai-agent')
os.environ['SMS_AGENT_CONFIG_DIR'] = os.path.expanduser('~/sms-ai-agent')

PORT = 8082

class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header('Content-type', 'text/html')
        self.end_headers()
        html = '''<!DOCTYPE html>
<html><head><title>SMS AI Agent</title>
<style>body{font-family:system-ui;max-width:600px;margin:40px auto;padding:20px;background:#1a1a2e;color:#eee}
h1{color:#4ecca3}input{width:100%;padding:12px;margin:10px 0;background:#16213e;color:#fff;border:1px solid #4ecca3;border-radius:8px}
button{padding:12px 24px;background:#4ecca3;color:#1a1a2e;border:none;border-radius:8px;cursor:pointer;font-weight:bold}
#response{margin-top:20px;padding:15px;background:#16213e;border-radius:8px;white-space:pre-wrap;min-height:40px}</style></head>
<body><h1>💬 SMS AI Agent</h1>
<p>Provider: local | Model: qwen2.5-coder-7b</p>
<input id="msg" placeholder="Type a message..."><button onclick="send()">Send</button>
<div id="response">Ready</div>
<script>async function send(){const m=document.getElementById('msg').value;
const r=await fetch('/chat',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({message:m})});
const d=await r.json();document.getElementById('response').textContent=d.response||d.error;document.getElementById('msg').value=''}
document.getElementById('msg').addEventListener('keypress',e=>{if(e.key==='Enter')send()})</script></body></html>'''
        self.wfile.write(html.encode())

    def do_POST(self):
        if self.path == '/chat':
            length = int(self.headers.get('Content-Length', 0))
            data = json.loads(self.rfile.read(length))
            msg = data.get('message', 'Hello')
            try:
                result = subprocess.run(
                    ['llama-cli', '-m', os.path.expanduser('~/models/qwen2.5-0.5b/planner-codey.gguf'),
                     '-t', '4', '-n', '128', '--temp', '0.7', '-p', f'User: {msg}\nAI: '],
                    capture_output=True, text=True, timeout=60
                )
                resp = result.stdout.strip().split('AI:')[-1].strip() if 'AI:' in result.stdout else result.stdout.strip()
                self.send_response(200)
                self.send_header('Content-type', 'application/json')
                self.end_headers()
                self.wfile.write(json.dumps({'response': resp[:500]}).encode())
            except Exception as e:
                self.send_response(500)
                self.send_header('Content-type', 'application/json')
                self.end_headers()
                self.wfile.write(json.dumps({'error': str(e)[:500]}).encode())

    def log_message(self, format, *args):
        print(f'  [{self.address_string()}] {args[0]}')

print(f'🚀 SMS AI Agent on http://127.0.0.1:{PORT}')
http.server.HTTPServer(('127.0.0.1', PORT), Handler).serve_forever()
