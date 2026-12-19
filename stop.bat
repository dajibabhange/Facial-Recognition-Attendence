@echo off
echo Stopping SmartFace services on ports 8000 and 5173...
for %%P in (8000 5173) do (
  for /f "tokens=5" %%A in ('netstat -ano ^| findstr ":%%P " ^| findstr "LISTENING"') do (
    taskkill /PID %%A /T /F >nul 2>nul
  )
)
echo Stop command sent. If a process remains, close its SmartFace command window.
pause
