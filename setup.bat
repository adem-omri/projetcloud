@echo off
REM Daily Task App - Quick Start Script for Windows

echo.
echo ==========================================
echo Daily Task App - Setup Script
echo ==========================================
echo.

REM Check Node.js
where node >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo Error: Node.js not found. Please install Node.js 16+
    exit /b 1
)

for /f "tokens=*" %%i in ('node -v') do set NODE_VERSION=%%i
for /f "tokens=*" %%i in ('npm -v') do set NPM_VERSION=%%i

echo.
echo Node.js version: %NODE_VERSION%
echo npm version: %NPM_VERSION%
echo.

REM Backend Setup
echo Setting up Backend...
cd backend
call npm install
echo Backend dependencies installed
echo.

REM Check .env file
if not exist .env (
    echo Creating .env from .env.example
    copy .env.example .env
    echo Please update backend\.env with your MySQL credentials
)

cd ..

REM Frontend Setup
echo Setting up Frontend...
cd frontend
call npm install
echo Frontend dependencies installed
echo.

REM Check .env file
if not exist .env (
    echo Creating .env from .env.example
    copy .env.example .env
)

cd ..

echo.
echo ==========================================
echo Setup Complete!
echo ==========================================
echo.
echo Next steps:
echo.
echo 1. Database Setup (MySQL):
echo    mysql -u root -p less backend\database.sql
echo.
echo 2. Start Backend (Terminal 1):
echo    cd backend
echo    npm run dev
echo.
echo 3. Start Frontend (Terminal 2):
echo    cd frontend
echo    npm run dev
echo.
echo 4. Open in Browser:
echo    http://localhost:3000
echo.
echo For detailed setup instructions, see SETUP_GUIDE.md
echo.
pause
