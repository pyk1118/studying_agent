@echo off
chcp 65001 >nul
title 惠学习 (Huixuexi) 依赖安装脚本
echo ============================================
echo   依赖安装脚本 (Python 3.10 - 3.12)
echo ============================================
echo.

set "PROJECT_ROOT=%~dp0"
cd /d "%PROJECT_ROOT%"

:: 1) 后端 Python 依赖
echo [1/2] 安装后端依赖 (requirements.txt)...
python -m venv venv
call venv\Scripts\activate.bat
python -m pip install --upgrade pip
pip install -r requirements.txt
if errorlevel 1 (
    echo [ERROR] 后端依赖安装失败，请检查 Python 版本(需 3.10-3.12)与网络。
    pause
    exit /b 1
)
echo [OK] 后端依赖安装完成

:: 2) 前端依赖
echo [2/2] 安装前端依赖 (webui/)...
cd /d "%PROJECT_ROOT%webui"
call npm install
if errorlevel 1 (
    echo [ERROR] 前端依赖安装失败，请检查 Node.js (需 18+) 与网络。
    pause
    exit /b 1
)
echo [OK] 前端依赖安装完成

echo.
echo ============================================
echo   依赖安装完成！运行 start.bat 启动项目。
echo ============================================
pause
