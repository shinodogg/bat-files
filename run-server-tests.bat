@echo off
chcp 65001 >nul
setlocal
REM Tailspin Toys backend Python test runner for Windows

REM Set script and project root directory
set SCRIPT_DIR=%~dp0
cd /d "%SCRIPT_DIR%..\"
set PROJECT_ROOT=%cd%\

REM Check if virtual environment exists
if not exist "%PROJECT_ROOT%venv\Scripts\python.exe" (
    echo [INFO] Virtual environment not found. Running setup-env.bat...
    call "%SCRIPT_DIR%setup-env.bat"
    if errorlevel 1 (
        echo [ERROR] Failed to run setup-env.bat.
        exit /b 1
    )
)

REM Move to server directory
cd /d "%PROJECT_ROOT%server"
if errorlevel 1 (
    echo [ERROR] Failed to change to server directory.
    exit /b 1
)

echo [INFO] Running server tests...

REM Run unittest with venv python
"%PROJECT_ROOT%venv\Scripts\python.exe" -m unittest discover -s tests -p "*.py"
set TEST_EXIT=%ERRORLEVEL%

if %TEST_EXIT% neq 0 (
    echo [ERROR] Tests failed.
    exit /b %TEST_EXIT%
)
echo [INFO] All tests passed successfully.
exit /b 0
endlocal