@echo off
title AI Environment Validator

echo.
echo ================================================================
echo                    AI Environment Validator                    
echo                     Comprehensive Testing                      
echo ================================================================
echo.

:: Check if running as administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo WARNING: Not running as administrator
    echo Some tests may not work properly.
    echo.
    pause
)

:: Check if AI Environment exists
if not exist "D:\AI_Environment" (
    echo ERROR: AI Environment not found at D:\AI_Environment
    echo Please run the installer first.
    echo.
    pause
    exit /b 1
)

:: Set paths
set "AI_ENV_PATH=D:\AI_Environment"
set "PYTHON_PATH=%AI_ENV_PATH%\Miniconda\envs\AI2025\python.exe"
set "VALIDATOR_PATH=%~dp0validator\system_validator.py"

:: Check if Python is available
if not exist "%PYTHON_PATH%" (
    echo ERROR: Python not found in conda environment
    echo Expected: %PYTHON_PATH%
    echo.
    pause
    exit /b 1
)

echo Starting AI Environment validation...
echo.

:: Run the validator
"%PYTHON_PATH%" "%VALIDATOR_PATH%"

set "VALIDATION_RESULT=%ERRORLEVEL%"

echo.
if %VALIDATION_RESULT% equ 0 (
    echo ================================================================
    echo                 VALIDATION COMPLETED SUCCESSFULLY!            
    echo ================================================================
    echo All systems are operational.
) else (
    echo ================================================================
    echo                 VALIDATION COMPLETED WITH ISSUES              
    echo ================================================================
    echo Please check the validation report for details.
)

echo.
echo Validation report saved to: %AI_ENV_PATH%\validation_report.json
echo Detailed logs available in: %AI_ENV_PATH%\Logs\
echo.

pause
exit /b %VALIDATION_RESULT%

