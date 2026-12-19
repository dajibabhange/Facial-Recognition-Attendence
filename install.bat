@echo off
setlocal
cd /d "%~dp0"
echo ==========================================
echo SmartFace - Windows installation
echo ==========================================
where python >nul 2>nul
if errorlevel 1 (echo ERROR: Python not found. Install Python 3.10 x64 and enable PATH.& pause& exit /b 1)
where node >nul 2>nul
if errorlevel 1 (echo ERROR: Node.js not found. Install Node.js LTS.& pause& exit /b 1)
python --version
node --version
npm --version
if not exist "backend\.venv\Scripts\python.exe" (
  echo Creating Python virtual environment...
  python -m venv backend\.venv
  if errorlevel 1 (echo ERROR: Could not create virtual environment.& pause& exit /b 1)
)
echo Upgrading pip...
backend\.venv\Scripts\python.exe -m pip install --upgrade pip
if errorlevel 1 (echo ERROR: pip upgrade failed.& pause& exit /b 1)
echo Installing backend dependencies. dlib may require C++ Build Tools and CMake on Windows...
backend\.venv\Scripts\python.exe -m pip install -r backend\requirements.txt
if errorlevel 1 (echo ERROR: Backend dependency installation failed. See README.md Windows dlib compatibility.& pause& exit /b 1)
echo Installing frontend dependencies...
cd frontend
call npm install
if errorlevel 1 (echo ERROR: npm install failed.& cd ..& pause& exit /b 1)
cd ..
if not exist "backend\.env" copy "backend\.env.example" "backend\.env" >nul
if not exist "backend\data" mkdir "backend\data"
if not exist "dataset\known_faces" mkdir "dataset\known_faces"
if not exist "attendance" mkdir "attendance"
echo Initializing database and checking imports...
pushd backend
.venv\Scripts\python.exe -c "import fastapi, cv2, face_recognition; from app.main import init_db; init_db(); print('Backend imports and database initialization OK')"
set CHECK_RESULT=%ERRORLEVEL%
popd
if not "%CHECK_RESULT%"=="0" (echo ERROR: Backend import/database check failed.& pause& exit /b 1)
echo.
echo Installation completed. Edit backend\.env before first use.
pause
