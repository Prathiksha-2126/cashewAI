@echo off
REM CashewAI Backend Setup for Windows
REM Team GreenSynapse | GDG Goa Agrithon 2026

echo.
echo  CashewAI Backend Setup (Windows)
echo ====================================
echo.

REM Check Python
python --version >nul 2>&1
IF ERRORLEVEL 1 (
    echo  Python not found. Install from https://python.org
    pause
    exit /b 1
)
echo  Python found

REM Create venv
IF NOT EXIST "venv" (
    echo  Creating virtual environment...
    python -m venv venv
)

REM Activate venv
call venv\Scripts\activate.bat

REM Install deps
echo  Installing dependencies...
pip install -q --upgrade pip
pip install -q -r requirements.txt
echo  Dependencies installed

REM Create .env if missing
IF NOT EXIST ".env" (
    copy .env.example .env
    echo.
    echo  .env created. Edit it and add your GEMINI_API_KEY
    echo  Get free key: https://aistudio.google.com/app/apikey
    echo.
)

echo.
echo  Starting server on http://localhost:8000
echo  Docs: http://localhost:8000/docs
echo.

python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
pause
