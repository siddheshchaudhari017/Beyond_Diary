@echo off
rem Double-click to open Beyond Diary in the browser. Uses little memory.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0dev.ps1" -Light
if errorlevel 1 (
  pause
  exit /b 1
)
start "" http://localhost:8025
start "" http://localhost:5050
