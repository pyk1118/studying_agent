@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ========================================
echo    Huixuexi (惠学习) Starter
echo ========================================
echo.

set "PROJECT_ROOT=%~dp0"
cd /d "%PROJECT_ROOT%"

echo [1/4] Checking Python...
python --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python not found
    pause
    exit /b 1
)
echo [OK] Python found

echo.
echo [2/4] Checking Node.js...
node --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Node.js not found
    pause
    exit /b 1
)
echo [OK] Node.js found

echo.
echo [3/4] Starting Backend (FastAPI)...
cd /d "%PROJECT_ROOT%"
start "Backend" cmd /c python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
echo [OK] Backend starting on port 8000

timeout /t 3 /nobreak >nul

echo.
echo [4/4] Starting WebUI (Vue 3 + Vite)...
cd /d "%PROJECT_ROOT%webui"
start "WebUI" cmd /c npm run dev
echo [OK] WebUI starting on port 3000

timeout /t 5 /nobreak >nul

echo.
echo ========================================
echo    Services Started Successfully
echo ========================================
echo.
echo Backend:  http://localhost:8000
echo WebUI:    http://localhost:3000
echo API Docs: http://localhost:8000/docs
echo.
echo Opening browser...
start http://localhost:3000

echo.
echo Close this window will NOT stop services.
echo To stop, close Backend and WebUI windows.
echo.
pause
