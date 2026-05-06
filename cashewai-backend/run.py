"""
run.py — One command to start everything
Starts the FastAPI server AND creates an ngrok tunnel automatically.
The public ngrok URL is printed and saved to ngrok_url.txt
so Prathiksha can paste it into the Flutter app.

Usage:
    python run.py
"""

import subprocess
import sys
import time
import os
import json
import urllib.request
import threading

PORT = 8000


def check_ngrok():
    """Check if ngrok is installed."""
    try:
        result = subprocess.run(
            ["ngrok", "version"],
            capture_output=True, text=True
        )
        return result.returncode == 0
    except FileNotFoundError:
        return False


def get_ngrok_url(retries=10, delay=1.5):
    """Poll ngrok's local API to get the public tunnel URL."""
    for i in range(retries):
        try:
            with urllib.request.urlopen(
                "http://localhost:4040/api/tunnels", timeout=3
            ) as resp:
                data = json.loads(resp.read())
                tunnels = data.get("tunnels", [])
                for t in tunnels:
                    if t.get("proto") == "https":
                        return t["public_url"]
                if tunnels:
                    return tunnels[0]["public_url"]
        except Exception:
            pass
        time.sleep(delay)
    return None


def start_ngrok():
    """Start ngrok tunnel in background."""
    subprocess.Popen(
        ["ngrok", "http", str(PORT)],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )


def start_server():
    """Start FastAPI server."""
    subprocess.run(
        [
            sys.executable, "-m", "uvicorn",
            "main:app",
            "--host", "0.0.0.0",
            "--port", str(PORT),
            "--reload"
        ]
    )


def main():
    print("\n🌱  CashewAI Backend Launcher")
    print("=" * 40)

    # ── Check .env ────────────────────────────────────────────────
    if not os.path.exists(".env"):
        print("⚠️  No .env file found. Creating from template...")
        if os.path.exists(".env.example"):
            import shutil
            shutil.copy(".env.example", ".env")
            print("   Created .env — add your GEMINI_API_KEY inside it\n")
        else:
            print("   .env.example not found. Create .env manually.\n")

    # ── Load .env ─────────────────────────────────────────────────
    if os.path.exists(".env"):
        with open(".env") as f:
            for line in f:
                line = line.strip()
                if line and not line.startswith("#") and "=" in line:
                    k, v = line.split("=", 1)
                    os.environ.setdefault(k.strip(), v.strip())

    api_key = os.environ.get("GEMINI_API_KEY", "")
    if not api_key or api_key == "your_gemini_api_key_here":
        print("⚠️  GEMINI_API_KEY not set → running in FALLBACK mode")
        print("   Pre-saved demo responses will be returned.\n")
        os.environ["USE_FALLBACK"] = "true"
    else:
        key_preview = api_key[:8] + "..." + api_key[-4:]
        print(f"✅  Gemini API key loaded ({key_preview})")
        os.environ["USE_FALLBACK"] = "false"

    # ── Start ngrok ───────────────────────────────────────────────
    use_ngrok = check_ngrok()
    if use_ngrok:
        print("🔗  Starting ngrok tunnel...")
        start_ngrok()
        time.sleep(2)
        url = get_ngrok_url()
        if url:
            print(f"\n{'='*40}")
            print(f"  PUBLIC URL (for Flutter app):")
            print(f"  {url}")
            print(f"{'='*40}")
            print(f"\n  Paste this in flutter_integration/api_service.dart:")
            print(f"  static const String baseUrl = '{url}';")
            print(f"\n  API docs: {url}/docs")
            # Save URL to file so teammates can copy it easily
            with open("ngrok_url.txt", "w") as f:
                f.write(url)
            print("\n  ✅  URL also saved to ngrok_url.txt")
        else:
            print("⚠️  Could not get ngrok URL. Check http://localhost:4040")
    else:
        print("⚠️  ngrok not found — server will only be accessible on local network")
        import socket
        local_ip = socket.gethostbyname(socket.gethostname())
        print(f"\n  Local URL: http://{local_ip}:{PORT}")
        print(f"  (Use this if Flutter device is on same WiFi)\n")
        print("  To install ngrok: https://ngrok.com/download")

    # ── Start FastAPI server (blocking) ───────────────────────────
    print(f"\n🚀  Server starting on http://localhost:{PORT}")
    print("   Press Ctrl+C to stop\n")
    start_server()


if __name__ == "__main__":
    main()
