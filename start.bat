@echo off
setlocal
cd /d "%~dp0"
if not exist "backend\.venv\Scripts\python.exe" (echo Run install.bat first.& pause& exit /b 1)
if not exist "frontend\node_modules" (echo Frontend dependencies missing. Run install.bat.& pause& exit /b 1)
if not exist "backend\.env" copy "backend\.env.example" "backend\.env" >nul
echo Starting SmartFace API and frontend...
start "SmartFace Backend" cmd /k "cd /d ""%~dp0backend"" && ..\backend\.venv\Scripts\python.exe -m uvicorn app.main:app --host 127.0.0.1 --port 8000"
timeout /t 2 /nobreak >nul
start "SmartFace Frontend" cmd /k "cd /d ""%~dp0frontend"" && npm run dev"
echo.
echo Backend API: http://127.0.0.1:8000
echo API docs:    http://127.0.0.1:8000/docs
echo Website:    http://127.0.0.1:5173
echo.
start "" "http://127.0.0.1:5173"
echo Close the two SmartFace command windows or run stop.bat to stop services.
