#!/usr/bin/env python3
"""
AI Model Runner - Chat with local GGUF models on Termux
Usage:
  python3 ~/run-model.py                    # Interactive chat (7B model)
  python3 ~/run-model.py --model 0.5b       # Fast mode (0.5B model)
  python3 ~/run-model.py --model embed      # Embedding mode
"""
import argparse
import os
import sys

MODELS = {
    "7b": os.path.expanduser("~/models/qwen2.5-coder-7b/qwen2.5-coder-7b-instruct-q4_k_m.gguf"),
    "0.5b": os.path.expanduser("~/models/qwen2.5-0.5b/planner-codey.gguf"),
    "embed": os.path.expanduser("~/models/nomic-embed/nomic-embed-text-v1.5.Q4_K_M.gguf"),
}

def check_llama():
    try:
        from llama_cpp import Llama
        return Llama
    except ImportError:
        print("❌ llama-cpp-python not installed!")
        print("   Run: CMAKE_ARGS=\"-DGGML_CPU=ON\" pip install llama-cpp-python")
        sys.exit(1)

def chat(model_path, n_ctx=2048):
    Llama = check_llama()
    print(f"Loading: {os.path.basename(model_path)}")
    print("This may take a minute...\n")

    llm = Llama(
        model_path=model_path,
        n_ctx=n_ctx,
        n_threads=4,
        n_gpu_layers=0,
        verbose=False,
    )

    print("═" * 50)
    print("  🤖 Model ready. Type 'quit' to exit.\n")

    messages = []
    while True:
        try:
            user = input("You: ").strip()
        except (EOFError, KeyboardInterrupt):
            print("\nBye!")
            break

        if user.lower() in ("quit", "exit", "q"):
            print("Bye!")
            break

        if not user:
            continue

        messages.append({"role": "user", "content": user})

        output = llm.create_chat_completion(
            messages=messages,
            max_tokens=512,
            temperature=0.7,
        )

        reply = output["choices"][0]["message"]["content"]
        messages.append({"role": "assistant", "content": reply})
        print(f"\n🤖 {reply}\n")

def embed(model_path):
    Llama = check_llama()
    print(f"Loading embedding model...")

    llm = Llama(
        model_path=model_path,
        n_ctx=512,
        n_threads=4,
        embedding=True,
        verbose=False,
    )

    while True:
        try:
            text = input("Text: ").strip()
        except (EOFError, KeyboardInterrupt):
            break
        if not text:
            continue

        embedding = llm.create_embedding(text)
        vec = embedding["data"]
        print(f"  Dim: {len(vec)}")
        print(f"  First 5: {[round(v, 4) for v in vec[:5]]}")

def main():
    parser = argparse.ArgumentParser(description="Run local AI models")
    parser.add_argument("--model", choices=["7b", "0.5b", "embed"], default="7b",
                       help="Model to use (default: 7b)")
    parser.add_argument("--ctx", type=int, default=2048, help="Context size")
    args = parser.parse_args()

    model_path = MODELS[args.model]
    if not os.path.exists(model_path):
        print(f"❌ Model not found: {model_path}")
        sys.exit(1)

    if args.model == "embed":
        embed(model_path)
    else:
        chat(model_path, args.ctx)

if __name__ == "__main__":
    main()
