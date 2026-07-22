@echo off
REM ==================================================
REM  Library Manager - Dev Container Launcher (Windows)
REM ==================================================
REM Double-click this file or run it from a command prompt.
REM It launches the PowerShell script with full permissions.
REM ==================================================

set "SCRIPT_DIR=%~dp0"
set "PS_FILE=%SCRIPT_DIR%start-dev.ps1"

REM Check if PowerShell is available
where powershell >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo ERROR: PowerShell not found. This script requires PowerShell.
    pause
    exit /b 1
)

REM Launch the PowerShell script
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PS_FILE%"

if %ERRORLEVEL% neq 0 (
    echo.
    echo Script finished with errors (exit code: %ERRORLEVEL%).
) else (
    echo.
    echo Done.
)

pause
