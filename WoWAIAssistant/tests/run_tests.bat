@echo off
REM Test runner script for WoW AI Assistant addon (Windows)

echo Running WoW AI Assistant Tests...
echo ==================================

REM Check if busted is installed
where busted >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo Error: busted is not installed
    echo Install with: luarocks install busted
    exit /b 1
)

REM Run tests
cd /d "%~dp0\.."
busted tests\ --verbose

REM Capture exit code
set EXIT_CODE=%ERRORLEVEL%

if %EXIT_CODE% EQU 0 (
    echo.
    echo ==================================
    echo All tests passed!
) else (
    echo.
    echo ==================================
    echo Some tests failed. Exit code: %EXIT_CODE%
)

exit /b %EXIT_CODE%
