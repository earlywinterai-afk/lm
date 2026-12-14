@echo off
setlocal
cd /d "%~dp0"

echo ==========================================
echo   Start backend :8087  and  frontend :5176
echo ==========================================

where java >nul 2>nul
if errorlevel 1 (
    echo [ERROR] java not found. Please install JDK 17+.
    pause
    exit /b 1
)
where npm >nul 2>nul
if errorlevel 1 (
    echo [ERROR] npm not found. Please install Node.js.
    pause
    exit /b 1
)

if exist "backend\target\wordgen-backend-1.0.0.jar" goto haveJar
echo [BUILD] backend jar not found, running mvn package...
pushd backend
call mvn -q -DskipTests package
if errorlevel 1 (
    echo [ERROR] maven build failed, see log above.
    popd
    pause
    exit /b 1
)
popd
:haveJar

if exist "frontend\node_modules" goto haveModules
echo [INSTALL] frontend dependencies not found, running npm install...
pushd frontend
call npm install
if errorlevel 1 (
    echo [ERROR] npm install failed.
    popd
    pause
    exit /b 1
)
popd
:haveModules

netstat -ano | findstr ":8087" | findstr "LISTENING" >nul
if errorlevel 1 (
    echo [START] backend  http://localhost:8087
    pushd backend
    start "backend-8087" cmd /k "java -jar target\wordgen-backend-1.0.0.jar --server.port=8087"
    popd
) else (
    echo [SKIP] port 8087 already in use, backend is probably running
)

netstat -ano | findstr ":5176" | findstr "LISTENING" >nul
if errorlevel 1 (
    echo [START] frontend http://localhost:5176
    pushd frontend
    start "frontend-5176" cmd /k "npm run dev"
    popd
) else (
    echo [SKIP] port 5176 already in use, frontend is probably running
)

echo Waiting for services to be ready...
ping -n 7 127.0.0.1 >nul
start "" http://localhost:5176
echo Done.
endlocal
