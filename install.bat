@echo off
setlocal enabledelayedexpansion
title AI Environment Installer

REM Initialize variables
set "START_STEP="
set "SHOW_HELP="
set "SHOW_STATUS="

REM Simple argument parsing
if "%1"=="--help" set "SHOW_HELP=1"
if "%1"=="-h" set "SHOW_HELP=1"
if "%1"=="--status" set "SHOW_STATUS=1"
if "%1"=="--step" set "START_STEP=%2"
if "%1"=="-s" set "START_STEP=%2"

REM Show help if requested
if defined SHOW_HELP goto show_help
if "%1"=="--step" if "%2"=="" goto show_help
if "%1"=="-s" if "%2"=="" goto show_help

REM Show status if requested
if defined SHOW_STATUS goto show_status

REM If --step provided, validate step number
if defined START_STEP (
    if !START_STEP! lss 1 goto invalid_step
    if !START_STEP! gtr 8 goto invalid_step
)

REM Continue to main installation
goto main_install

:show_help
echo.
echo ================================================================
echo                   AI Environment Installer
echo                    Command Line Options
echo ================================================================
echo.
echo Usage: install.bat [options]
echo.
echo Options:
echo   --step N, -s N     Start installation from step N (1-8)
echo   --status           Show current installation status
echo   --help, -h         Show this help message
echo.
echo Installation Steps:
echo   1. Check prerequisites
echo   2. Create directory structure
echo   3. Install Miniconda
echo   4. Create AI2025 environment
echo   5. Install VS Code
echo   6. Install Python packages
echo   7. Install Ollama and LLM models
echo   8. Finalize installation
echo.
echo Examples:
echo   install.bat                    # Start from last failed step
echo   install.bat --step 3           # Start from step 3 (Miniconda)
echo   install.bat --status           # Show installation status
echo.
pause
exit /b 0

:show_status
echo.
echo ================================================================
echo                AI Environment Installation Status
echo ================================================================
echo.

REM Check if Python is available
python --version >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: Python not found. Cannot show detailed status.
    echo.
    echo Basic status check:
    if exist "D:\AI_Environment" (
        echo [OK] AI Environment directory exists
        if exist "D:\AI_Environment\Miniconda" echo [OK] Miniconda installed
        if exist "D:\AI_Environment\VSCode" echo [OK] VS Code installed
        if exist "D:\AI_Environment\Ollama" echo [OK] Ollama installed
        if exist "D:\AI_Environment\activate_ai_env.bat" echo [OK] Activation script exists
    ) else (
        echo [ERROR] AI Environment not found on D: drive
    )
    echo.
    echo For detailed status, ensure Python is installed.
    pause
    exit /b 0
)

REM Run status checker
echo Checking installation status...
echo.
python "%~dp0src\status_checker.py"
echo.
pause
exit /b 0

:invalid_step
echo ERROR: Invalid step number '%START_STEP%'. Must be between 1 and 8.
pause
exit /b 1

:main_install
echo.
echo ================================================================
echo                    AI Environment Installer                    
echo                     Portable AI Development                    
echo ================================================================
echo.

REM Check if running as administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: This installer must be run as administrator.
    echo Please right-click install.bat and select "Run as administrator"
    echo.
    pause
    exit /b 1
)

REM Check if D: drive exists
if not exist "D:\" (
    echo ERROR: Drive D: not found.
    echo Please connect your USB drive and assign it drive letter D:
    echo.
    pause
    exit /b 1
)

REM Simple disk space check
echo Checking available disk space on D: drive...
dir D:\ | find "bytes free"
echo.

echo WARNING: Please ensure you have at least 50GB free space on D: drive
echo Installation will fail if there is insufficient space.
echo.
pause

echo Starting AI Environment installation...
echo Target drive: D:
echo Installation path: D:\AI_Environment
echo.

REM Validate start step parameter
if defined START_STEP (
    echo Starting installation from step !START_STEP!...
    echo.
)

echo Running installation manager...

REM Check if Python is available
python --version >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: Python not found. 
    echo Please install Python 3.7+ and ensure it's in your PATH.
    echo.
    pause
    exit /b 1
)

REM Run the installation manager
if defined START_STEP (
    python "%~dp0src\install_manager.py" --step !START_STEP!
) else (
    python "%~dp0src\install_manager.py"
)

REM Check installation result
if %errorlevel% equ 0 (
    echo.
    echo ================================================================
    echo                   INSTALLATION COMPLETED!
    echo ================================================================
    echo.
    echo The AI Environment has been successfully installed on D: drive.
    echo.
    echo To start using the AI Environment:
    echo 1. Open: D:\AI_Environment\activate_ai_env.bat
    echo 2. Or run: install.bat --status (to verify installation)
    echo.
    echo The environment includes:
    echo - Python 3.10 with conda (AI2025 environment)
    echo - VS Code with AI/ML extensions
    echo - Ollama with local LLM models
    echo - 30+ AI/ML Python packages
    echo - Project templates and examples
    echo.
) else (
    echo.
    echo ================================================================
    echo                   INSTALLATION FAILED!
    echo ================================================================
    echo.
    echo Installation completed with errors.
    echo Please check the log files in the logs folder for details.
    echo.
    echo Common solutions:
    echo - Ensure you have administrator privileges
    echo - Check internet connection
    echo - Verify sufficient disk space on D: drive
    echo - Temporarily disable antivirus software
    echo.
    echo To retry:
    echo - Full retry: install.bat
    echo - From specific step: install.bat --step N
    echo - Check status: install.bat --status
    echo.
)

echo Press any key to exit...
pause >nul
exit /b 0

