@echo off
title AegisZT Zero Trust Demo Launcher
echo ========================================================
echo   Starting AegisZT Zero Trust Architecture Demo
echo ========================================================
echo.

set "ROOT=%~dp0"
set "BACKEND_PY=%ROOT%backend\.venv\Scripts\python.exe"

if not exist "%BACKEND_PY%" (
    echo [ERROR] Virtual environment python.exe not found at %BACKEND_PY%
    echo Please make sure backend virtualenv is set up.
    pause
    exit /b 1
)

echo [1/2] Starting FastAPI Backend on http://127.0.0.1:8000 ...
start "AegisZT Backend (FastAPI)" cmd /k "cd /d "%ROOT%backend" && "%BACKEND_PY%" -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload"

echo [2/2] Starting React Vite Frontend on http://127.0.0.1:5173 ...
start "AegisZT Frontend (Vite)" cmd /k "cd /d "%ROOT%frontend" && npm run dev"

echo.
echo ========================================================
echo   Both servers launched successfully!
echo   Frontend Web UI : http://127.0.0.1:5173
echo   Backend API     : http://127.0.0.1:8000/docs
echo ========================================================
echo.
timeout /t 4 >nul
start http://127.0.0.1:5173
