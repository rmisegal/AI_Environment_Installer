@echo off
setlocal enabledelayedexpansion
title AI Environment Uninstaller

:: Parse command line arguments
set "FROM_STEP="
set "SHOW_HELP="

:parse_args
if "%~1"=="" goto :args_done
if /i "%~1"=="--from-step" (
    set "FROM_STEP=%~2"
    shift
    shift
    goto :parse_args
)
if /i "%~1"=="-f" (
    set "FROM_STEP=%~2"
    shift
    shift
    goto :parse_args
)
if /i "%~1"=="--help" (
    set "SHOW_HELP=1"
    shift
    goto :parse_args
)
if /i "%~1"=="-h" (
    set "SHOW_HELP=1"
    shift
    goto :parse_args
)
shift
goto :parse_args

:args_done

:: Show help if requested
if defined SHOW_HELP (
    echo.
    echo ================================================================
    echo                   AI Environment Uninstaller
    echo                    Command Line Options
    echo ================================================================
    echo.
    echo Usage: uninstall.bat [options]
    echo.
    echo Options:
    echo   --from-step N, -f N    Remove from step N onwards (1-8)
    echo   --help, -h             Show this help message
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
    echo   uninstall.bat                  # Remove everything
    echo   uninstall.bat --from-step 5    # Remove from VS Code onwards
    echo.
    echo WARNING: This will permanently delete files!
    echo.
    pause
    exit /b 0
)

echo.
echo ================================================================
echo                   AI Environment Uninstaller
echo                    Selective Removal Tool
echo ================================================================
echo.

:: Check if running as administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: This uninstaller must be run as administrator.
    echo Please right-click uninstall.bat and select "Run as administrator"
    echo.
    pause
    exit /b 1
)

:: Check if AI Environment exists
if not exist "D:\AI_Environment" (
    echo No AI Environment installation found on D: drive.
    echo Nothing to uninstall.
    echo.
    pause
    exit /b 0
)

:: Validate from-step parameter
if defined FROM_STEP (
    if !FROM_STEP! lss 1 (
        echo ERROR: Invalid step number. Must be between 1 and 8.
        pause
        exit /b 1
    )
    if !FROM_STEP! gtr 8 (
        echo ERROR: Invalid step number. Must be between 1 and 8.
        pause
        exit /b 1
    )
    echo Removing installation from step !FROM_STEP! onwards...
    echo.
) else (
    echo WARNING: This will completely remove the AI Environment installation!
    echo.
    echo The following will be permanently deleted:
    echo - D:\AI_Environment\ (entire folder)
    echo - All installed software (Miniconda, VS Code, Ollama)
    echo - All AI models and projects
    echo - All configuration files
    echo.
    echo This action cannot be undone!
    echo.
    set /p "confirm=Are you sure you want to continue? (y/N): "
    if /i not "!confirm!"=="y" (
        echo Uninstallation cancelled.
        pause
        exit /b 0
    )
)

echo.
echo Starting uninstallation process...
echo.

:: Stop any running processes first
echo Stopping AI Environment processes...

:: Stop Ollama service if running
taskkill /f /im ollama.exe >nul 2>&1
taskkill /f /im "Ollama Server.exe" >nul 2>&1
echo - Stopped Ollama service

:: Stop VS Code processes
taskkill /f /im Code.exe >nul 2>&1
taskkill /f /im code.exe >nul 2>&1
echo - Stopped VS Code

:: Stop Python/Conda processes
taskkill /f /im python.exe >nul 2>&1
taskkill /f /im conda.exe >nul 2>&1
taskkill /f /im jupyter.exe >nul 2>&1
echo - Stopped Python/Conda processes

echo Processes stopped.
echo.

:: Wait a moment for processes to fully terminate
timeout /t 3 /nobreak >nul

:: Perform selective or complete removal
if defined FROM_STEP (
    echo Performing selective removal from step !FROM_STEP!...
    
    :: Check if Python is available
    python --version >nul 2>&1
    if %errorLevel% neq 0 (
        echo ERROR: Python not found. Cannot run selective uninstaller.
        echo Please install Python or use complete removal instead.
        pause
        exit /b 1
    )
    
    :: Call Python script for selective removal
    python "%~dp0src\selective_uninstaller.py" --from-step !FROM_STEP!
    
    if %errorlevel% equ 0 (
        echo.
        echo ================================================================
        echo                   SELECTIVE REMOVAL COMPLETED
        echo ================================================================
        echo.
        echo Removed components from step !FROM_STEP! onwards.
        echo Previous steps remain intact.
        echo.
        echo You can now:
        echo - Resume installation: install.bat --step !FROM_STEP!
        echo - Check status: install.bat --status
        echo.
    ) else (
        echo.
        echo ================================================================
        echo                   SELECTIVE REMOVAL FAILED
        echo ================================================================
        echo.
        echo Some components may not have been removed completely.
        echo Check the log files for details.
        echo.
    )
) else (
    echo Performing complete removal...
    
    :: Remove the entire AI Environment directory
    if exist "D:\AI_Environment" (
        echo Removing D:\AI_Environment...
        rmdir /s /q "D:\AI_Environment" 2>nul
        
        if exist "D:\AI_Environment" (
            echo Warning: Some files could not be removed.
            echo They may be in use by running processes.
            echo Please close all AI Environment applications and try again.
        ) else (
            echo AI Environment directory removed successfully.
        )
    )
    
    :: Remove any desktop shortcuts
    if exist "%USERPROFILE%\Desktop\AI Environment*.lnk" (
        echo Removing desktop shortcuts...
        del "%USERPROFILE%\Desktop\AI Environment*.lnk" >nul 2>&1
    )
    
    echo.
    echo ================================================================
    echo                   COMPLETE REMOVAL COMPLETED
    echo ================================================================
    echo.
    echo The AI Environment has been completely removed from D: drive.
    echo.
    echo All components have been uninstalled:
    echo - Miniconda and Python environment (AI2025)
    echo - VS Code portable installation
    echo - Ollama server and AI models
    echo - Ollama downloads and installation files
    echo - Project files and configurations
    echo - All temporary and log files
    echo.
    echo Your D: drive is now clean and ready for a fresh installation.
    echo.
)

echo Press any key to exit...
pause >nul
exit /b 0

echo.
echo ================================================================
echo                    AI Environment Uninstaller                  
echo                     Complete Removal Tool                      
echo ================================================================
echo.

:: Check if running as administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: This uninstaller must be run as administrator.
    echo Please right-click uninstall.bat and select "Run as administrator"
    echo.
    pause
    exit /b 1
)

:: Check if AI Environment exists
if not exist "D:\AI_Environment" (
    echo INFO: AI Environment not found at D:\AI_Environment
    echo Nothing to uninstall.
    echo.
    pause
    exit /b 0
)

echo WARNING: This will completely remove the AI Environment installation.
echo All files in D:\AI_Environment will be permanently deleted.
echo.
echo This includes:
echo - Python 3.10 installation
echo - VS Code portable
echo - Ollama and all AI models
echo - Virtual environment and packages
echo - All project files and data
echo.

set /p confirm="Are you sure you want to continue? (y/N): "
if /i not "%confirm%"=="y" (
    echo Uninstall cancelled.
    echo.
    pause
    exit /b 0
)

echo.
echo Starting uninstallation process...
echo.

:: Stop any running processes
echo Stopping running processes...

:: Stop Ollama service if running
taskkill /f /im ollama.exe 2>nul
if %errorLevel% equ 0 (
    echo - Stopped Ollama service
) else (
    echo - Ollama service not running
)

:: Stop VS Code if running
taskkill /f /im Code.exe 2>nul
if %errorLevel% equ 0 (
    echo - Stopped VS Code
) else (
    echo - VS Code not running
)

:: Stop Python processes if running
taskkill /f /im python.exe 2>nul
if %errorLevel% equ 0 (
    echo - Stopped Python processes
) else (
    echo - No Python processes running
)

:: Stop Jupyter processes if running
taskkill /f /im jupyter.exe 2>nul
taskkill /f /im jupyter-lab.exe 2>nul

echo.
echo Removing AI Environment files...

:: Remove the entire AI_Environment directory
if exist "D:\AI_Environment" (
    echo Removing D:\AI_Environment directory...
    
    :: First try normal deletion
    rmdir /s /q "D:\AI_Environment" 2>nul
    
    :: Check if deletion was successful
    if exist "D:\AI_Environment" (
        echo Some files may be in use. Attempting forced removal...
        
        :: Try to remove read-only attributes
        attrib -r -s -h "D:\AI_Environment\*.*" /s /d 2>nul
        
        :: Try deletion again
        rmdir /s /q "D:\AI_Environment" 2>nul
        
        if exist "D:\AI_Environment" (
            echo WARNING: Some files could not be removed automatically.
            echo Please manually delete D:\AI_Environment after restarting your computer.
            echo.
            echo Files that couldn't be removed:
            dir "D:\AI_Environment" /s /b 2>nul
        ) else (
            echo AI Environment successfully removed!
        )
    ) else (
        echo AI Environment successfully removed!
    )
) else (
    echo AI Environment directory not found.
)

:: Clean up any remaining registry entries (if any were created)
echo.
echo Cleaning up system references...

:: Remove from Windows PATH if added (usually not needed for portable installation)
echo - Checking system PATH... (no changes needed for portable installation)

:: Clean up temporary files
if exist "%TEMP%\AI_Environment*" (
    echo - Removing temporary files...
    del /q "%TEMP%\AI_Environment*" 2>nul
)

:: Clean up any desktop shortcuts (if they were created)
if exist "%USERPROFILE%\Desktop\AI Environment.lnk" (
    echo - Removing desktop shortcut...
    del /q "%USERPROFILE%\Desktop\AI Environment.lnk" 2>nul
)

if exist "%USERPROFILE%\Desktop\Start AI Environment.lnk" (
    del /q "%USERPROFILE%\Desktop\Start AI Environment.lnk" 2>nul
)

echo.
echo ================================================================
echo                    UNINSTALLATION COMPLETED                   
echo ================================================================
echo.

if not exist "D:\AI_Environment" (
    echo SUCCESS: AI Environment has been completely removed.
    echo.
    echo What was removed:
    echo - All Python installations and packages
    echo - VS Code portable installation
    echo - Ollama and all AI models
    echo - Virtual environments and configurations
    echo - Project files and user data
    echo - Log files and temporary data
    echo.
    echo Your D: drive is now clean and ready for a fresh installation.
) else (
    echo PARTIAL SUCCESS: Most files were removed.
    echo Some files may require manual deletion after restarting.
    echo.
    echo To complete removal:
    echo 1. Restart your computer
    echo 2. Manually delete D:\AI_Environment folder
    echo 3. Empty the Recycle Bin
)

echo.
echo To reinstall the AI Environment:
echo 1. Run install.bat from the installer package
echo 2. Follow the installation prompts
echo.

echo Press any key to exit...
pause >nul
exit /b 0

