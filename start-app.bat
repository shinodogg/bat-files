@echo off
chcp 65001 >nul
setlocal

REM Save initial directory
set SCRIPT_DIR=%~dp0
cd /d "%SCRIPT_DIR%..\
set INITIAL_DIR=%cd%\

echo Starting API (Flask) server...

REM Environment setup
call "%SCRIPT_DIR%setup-env.bat"
if %errorlevel% neq 0 (
    echo Error: Failed to run setup-env.bat.
    cd /d "%INITIAL_DIR%"
    exit /b %errorlevel%
)

REM Activate Flask virtual environment and install dependencies
cd /d "%INITIAL_DIR%"
if exist venv (
    call venv\Scripts\activate.bat
    if exist server\requirements.txt (
        pip install -r server\requirements.txt
    )
)

REM Move to server directory
if not exist server (
    echo Error: server directory not found
    cd /d "%INITIAL_DIR%"
    exit /b 1
)
cd server
set FLASK_DEBUG=1
set FLASK_PORT=5100

REM Activate virtual environment and start Flask server
start "Flask Server" cmd /c "call ..\venv\Scripts\activate.bat && py app.py"
if %errorlevel% neq 0 (
    echo Error: Failed to start Flask server.
    cd /d "%INITIAL_DIR%"
    exit /b 1
)

REM Move to client directory
cd ..
if not exist client (
    echo Error: client directory not found
    cd /d "%INITIAL_DIR%"
    exit /b 1
)
cd client
echo Starting client (Astro)...
call npm install
start "Astro Client" cmd /c "npm run dev -- --no-clearScreen"
if %errorlevel% neq 0 (
    echo Error: Failed to start Astro client.
    cd /d "%INITIAL_DIR%"
    exit /b 1
)

REM Wait for 5 seconds
timeout /t 5 >nul

REM Show server URLs
echo.
echo Server (Flask) running at: http://localhost:5100
echo Client (Astro) server running at: http://localhost:4321
echo.
echo Application started in separate windows. Please open the client URL in your browser.
echo To stop, close the two new windows.
pause
endlocal