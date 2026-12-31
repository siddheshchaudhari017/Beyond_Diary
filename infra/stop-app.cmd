@echo off
rem Double-click to stop Beyond Diary. The database and test inbox keep running.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0dev.ps1" -Stop
pause
