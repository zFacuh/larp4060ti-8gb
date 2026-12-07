@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\launch.ps1" -Resolution 1080p -DefaultStreamBudget 2200 %*
pause
