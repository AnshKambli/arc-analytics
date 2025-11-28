@echo off
echo ========================================
echo Docker Desktop Complete Fix
echo ========================================
echo.
echo This will enable all required Windows features for Docker.
echo.
echo IMPORTANT: This requires Administrator privileges!
echo.
pause

PowerShell -NoProfile -ExecutionPolicy Bypass -Command "& {Start-Process PowerShell -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File ""%~dp0fix-docker-complete.ps1""' -Verb RunAs}"
