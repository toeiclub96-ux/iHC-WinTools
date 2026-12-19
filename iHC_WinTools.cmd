@echo off
setlocal
title iHC WinTools Utility Launcher

:: ====================================================================
::  Set your GitHub username below after pushing to GitHub (Public Repo)
::  Example: set "GITHUB_RAW_BASE=https://raw.githubusercontent.com/toeiclub96-ux/iHC-WinTools/main"
:: ====================================================================
set "GITHUB_RAW_BASE=https://raw.githubusercontent.com/toeiclub96-ux/iHC-WinTools/main"

:: Auto-elevate to Administrator if needed
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Administrator privileges...
    powershell -NoProfile -Command "Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', ([char]34 + '%~f0' + [char]34) -Verb RunAs"
    exit /b 0
)

:: 1. Local mode: run directly if app\main.ps1 exists next to this .cmd
if exist "%~dp0app\main.ps1" (
    echo Launching iHC WinTools Utility ^(Local Mode^)...
    powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%~dp0app\main.ps1" -Mode Local -BaseDir "%~dp0app"
    exit /b %errorlevel%
)

:: 2. Online mode: download latest config.json & main.ps1 from GitHub
echo %GITHUB_RAW_BASE% | find "YOUR_GITHUB_USER" >nul
if %errorlevel%==0 (
    echo [ERROR] Please set your GitHub username in iHC_WinTools.cmd ^(GITHUB_RAW_BASE^),
    echo or place the "app" folder next to this .cmd file for Local Mode.
    echo.
    pause
    exit /b 1
)

set "CACHE_DIR=%TEMP%\iHC_WinTools"
if not exist "%CACHE_DIR%" mkdir "%CACHE_DIR%"

echo Downloading latest iHC WinTools Utility from GitHub...
powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $wc = New-Object System.Net.WebClient; $wc.Encoding = [System.Text.Encoding]::UTF8; $cfg = $wc.DownloadString('%GITHUB_RAW_BASE%/app/config.json'); $ps1 = $wc.DownloadString('%GITHUB_RAW_BASE%/app/main.ps1'); $utf8Bom = New-Object System.Text.UTF8Encoding($true); [System.IO.File]::WriteAllText('%CACHE_DIR%\config.json', $cfg, $utf8Bom); [System.IO.File]::WriteAllText('%CACHE_DIR%\main.ps1', $ps1, $utf8Bom)"
if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Failed to download from GitHub. Check internet connection or GITHUB_RAW_BASE URL.
    echo URL: %GITHUB_RAW_BASE%
    echo.
    pause
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%CACHE_DIR%\main.ps1" -Mode Online -BaseDir "%CACHE_DIR%"
exit /b %errorlevel%
