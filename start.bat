@echo off
rem muse2api portable launcher for Windows 10/11
rem All messages here are ASCII on purpose: batch file encoding never breaks display.
chcp 65001 >nul
setlocal enabledelayedexpansion
cd /d "%~dp0"

set PYTHONUTF8=1
set PYTHONIOENCODING=utf-8

echo ===============================================
echo   muse2api portable launcher (Windows)
echo ===============================================
echo.

rem ---------- 1. locate Python 3.10+ ----------
set "PY="
where py >nul 2>nul
if not errorlevel 1 (
    py -3 -c "import sys; raise SystemExit(0 if sys.version_info>=(3,10) else 1)" >nul 2>nul
    if not errorlevel 1 set "PY=py -3"
)
if not defined PY (
    where python >nul 2>nul
    if not errorlevel 1 (
        python -c "import sys; raise SystemExit(0 if sys.version_info>=(3,10) else 1)" >nul 2>nul
        if not errorlevel 1 set "PY=python"
    )
)
if not defined PY (
    echo [ERROR] Python 3.10+ not found.
    echo         Install from https://www.python.org/downloads/windows/
    echo         and tick "Add python.exe to PATH", then run this file again.
    echo.
    pause
    exit /b 1
)
for /f "delims=" %%v in ('%PY% -V 2^>^&1') do echo [1/4] Using %%v

rem ---------- 2. virtualenv ----------
if not exist ".venv\Scripts\python.exe" (
    echo [2/4] Creating .venv ...
    %PY% -m venv .venv
    if errorlevel 1 (
        echo [ERROR] Failed to create virtualenv.
        pause
        exit /b 1
    )
) else (
    echo [2/4] .venv already exists
)

rem ---------- 3. dependencies ----------
if not exist ".venv\.deps-ok" (
    echo [3/4] Installing dependencies, first run takes 1-2 minutes ...
    ".venv\Scripts\python.exe" -m pip install --quiet --upgrade pip
    ".venv\Scripts\python.exe" -m pip install --quiet -r requirements.txt
    if errorlevel 1 (
        echo [ERROR] pip install failed. Check your network and retry.
        pause
        exit /b 1
    )
    type nul > ".venv\.deps-ok"
) else (
    echo [3/4] Dependencies ready
)

rem ---------- 4. config ----------
if not exist ".env" (
    copy /y ".env.example" ".env" >nul
    echo [4/4] Created .env  ^(listen on 127.0.0.1:18610 by default^)
) else (
    echo [4/4] .env already exists
)

rem ---------- read effective host/port/key ----------
for /f "tokens=1,2,3*" %%a in ('".venv\Scripts\python.exe" -c "import config;c=config.CFG;print(c.host,c.port,'set' if c.api_key else 'auto-generated on first start')"') do (
    set "HOST=%%a"
    set "PORT=%%b"
    set "KEYSTATE=%%c %%d"
)
rem fallback: never let uvicorn receive an empty host (that means 0.0.0.0)
if not defined HOST set "HOST=127.0.0.1"
if not defined PORT set "PORT=18610"
if not defined KEYSTATE set "KEYSTATE=auto-generated on first start"

for /f "delims=" %%c in ('".venv\Scripts\python.exe" -c "import config;print(config.CFG.chromium)"') do set "CHROME=%%c"

echo.
echo  Browser : !CHROME!
echo  API Key : !KEYSTATE!  (also in .env as MUSE2API_KEY)
echo  Admin   : http://127.0.0.1:!PORT!/admin
echo  Stop    : press Ctrl+C
echo.

".venv\Scripts\python.exe" -m uvicorn app:app --host !HOST! --port !PORT!

echo.
echo Server exited. If you saw an error above, screenshot it.
pause
