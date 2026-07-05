@echo off
:: Check for administrative privileges
net session >nul 2>&1
if %errorLevel% == 0 (
    goto :Admin
) else (
    echo ======================================================
    echo  Requesting administrative privileges for elevation...
    echo ======================================================
    powershell -Command "Start-Process '%~dpnx0' -Verb RunAs"
    exit /b
)

:Admin
:: Ensure we are in the correct script directory
cd /d "%~dp0"
title Windows User Profile Renamer Control Panel

:Menu
cls
color 0B
echo =====================================================================
echo              Windows User Profile Renamer Control Panel
echo =====================================================================
echo.
echo   [1] Step 1: Create Temporary Admin (temp / 123456)
echo   [2] Step 2: Run Profile Renamer (DO NOT run from main account)
echo   [3] Step 3: Remove Temporary Admin (Cleanup)
echo   [4] Read Documentation (README.md)
echo   [5] Exit
echo.
echo =====================================================================
set /p choice="Enter your choice (1-5): "

if "%choice%"=="1" goto :CreateTemp
if "%choice%"=="2" goto :RenameProfile
if "%choice%"=="3" goto :RemoveTemp
if "%choice%"=="4" goto :OpenReadme
if "%choice%"=="5" goto :Exit
echo Invalid option, please try again.
timeout /t 2 >nul
goto :Menu

:CreateTemp
cls
echo =====================================================================
echo  Running: scripts\create_temp_admin.ps1
echo =====================================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\create_temp_admin.ps1"
echo.
echo =====================================================================
pause
goto :Menu

:RenameProfile
cls
echo =====================================================================
echo  Running: scripts\rename_profile.ps1
echo =====================================================================
echo.
echo  CRITICAL WARNING: 
echo  This script must be run while logged into the 'temp' account.
echo  If you run this while logged into the account you are renaming,
echo  the process will FAIL because the profile folder will be locked.
echo.
set /p confirm="Are you sure you want to run the rename script now? (y/n): "
if /i "%confirm%"=="y" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\rename_profile.ps1"
) else (
    echo Operations cancelled.
)
echo.
echo =====================================================================
pause
goto :Menu

:RemoveTemp
cls
echo =====================================================================
echo  Running: scripts\remove_temp_admin.ps1
echo =====================================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts\remove_temp_admin.ps1"
echo.
echo =====================================================================
pause
goto :Menu

:OpenReadme
cls
echo Opening README.md...
start "" "README.md"
goto :Menu

:Exit
exit
