#!/bin/bash
# ================================================================
# CashewAI Backend — One-shot setup & run script
# Team GreenSynapse | GDG Goa Agrithon 2026
#
# Run this once to set everything up:
#   chmod +x setup.sh && ./setup.sh
# ================================================================

set -e  # Stop on any error

echo ""
echo "🌱 CashewAI Backend Setup"
echo "========================="
echo ""

# ── 1. Check Python ────────────────────────────────────────────
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 not found. Install from https://python.org"
    exit 1
fi
PYTHON_VER=$(python3 --version)
echo "✅ $PYTHON_VER found"

# ── 2. Create virtual environment ─────────────────────────────
if [ ! -d "venv" ]; then
    echo "📦 Creating virtual environment..."
    python3 -m venv venv
    echo "✅ Virtual environment created"
else
    echo "✅ Virtual environment already exists"
fi

# ── 3. Activate venv ──────────────────────────────────────────
source venv/bin/activate 2>/dev/null || source venv/Scripts/activate 2>/dev/null
echo "✅ Virtual environment activated"

# ── 4. Install dependencies ────────────────────────────────────
echo ""
echo "📦 Installing dependencies..."
pip install -q --upgrade pip
pip install -q -r requirements.txt
echo "✅ All dependencies installed"

# ── 5. Set up .env ─────────────────────────────────────────────
if [ ! -f ".env" ]; then
    cp .env.example .env
    echo ""
    echo "⚠️  .env file created from template."
    echo "   IMPORTANT: Edit .env and add your GEMINI_API_KEY"
    echo "   Get a free key at: https://aistudio.google.com/app/apikey"
    echo ""
else
    echo "✅ .env file exists"
fi

# ── 6. Check if API key is set ─────────────────────────────────
if grep -q "your_gemini_api_key_here" .env; then
    echo ""
    echo "⚠️  WARNING: GEMINI_API_KEY not set in .env"
    echo "   The server will start in FALLBACK MODE"
    echo "   (pre-saved responses will be returned)"
    echo ""
fi

# ── 7. Start server ────────────────────────────────────────────
echo ""
echo "🚀 Starting CashewAI server on http://localhost:8000"
echo "   API docs: http://localhost:8000/docs"
echo "   Health:   http://localhost:8000/health"
echo ""
echo "   Press Ctrl+C to stop"
echo ""

python3 -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
