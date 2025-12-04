@echo off
chcp 65001 >nul
setlocal
REM Python virtual environment and dependency setup

REM Set script and project root directory
set SCRIPT_DIR=%~dp0
cd /d "%SCRIPT_DIR%..\"
set PROJECT_ROOT=%cd%\

REM Create and activate virtual environment
if exist venv (
    echo Virtual environment already exists.
) else (
    py -m venv venv
    if errorlevel 1 (
        echo Error: Failed to create virtual environment.
        exit /b 1
    )
)
call venv\Scripts\activate.bat || (
    echo Error: Failed to activate virtual environment.
    exit /b 1
)

REM Install Python dependencies
if exist server\requirements.txt (
    echo Installing Python dependencies...
    pip install -r server\requirements.txt
    if errorlevel 1 (
        echo Error: Failed to install Python dependencies.
        exit /b 1
    )
) else (
    echo Error: server\requirements.txt not found.
    exit /b 1
)

REM Install client dependencies
if exist client (
    cd /d client || (
        echo Error: Failed to move to client directory.
        exit /b 1
    )
    echo Installing client dependencies...
    npm install
    if errorlevel 1 (
        echo Error: Failed to install client dependencies.
        exit /b 1
    )
    cd /d "%PROJECT_ROOT%"
) else (
    echo Error: client directory not found.
    exit /b 1
)

REM Return to project root
cd /d "%PROJECT_ROOT%"
endlocal
