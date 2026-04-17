@echo off
title LibraSys - Compile, Deploy & Run
color 0A

echo.
echo ================================================
echo   LibraSys - Compile, Deploy and Run
echo ================================================
echo.

:: ── Configuration ────────────────────────────────
set PROJECT_DIR=%~dp0
set TOMCAT_HOME=C:\Program Files\Apache Software Foundation\Tomcat 11.0
set WEBAPP=%TOMCAT_HOME%\webapps\LibraSys
set JAVA_HOME=C:\Program Files\Java\jdk-17
set JAVAC=%JAVA_HOME%\bin\javac.exe
set SERVLET_JAR=%PROJECT_DIR%librasys\WEB-INF\lib\servlet-api.jar
set CLASSES_DIR=%PROJECT_DIR%librasys\WEB-INF\classes
set MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe
:: ─────────────────────────────────────────────────

:: Check admin rights
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Please run this script as Administrator.
    echo Right-click DEPLOY.bat and select "Run as administrator"
    pause
    exit /b 1
)

:: ── Step 1: Compile ───────────────────────────────
echo [1/4] Compiling Java source files...
echo.

if not exist "%JAVAC%" (
    echo [ERROR] javac not found at: %JAVAC%
    echo Check JAVA_HOME in this script.
    pause
    exit /b 1
)

if not exist "%SERVLET_JAR%" (
    echo [ERROR] servlet-api.jar not found at: %SERVLET_JAR%
    pause
    exit /b 1
)

:: Sync latest source files into librasys/WEB-INF/classes (java files for reference)
xcopy /Y /Q "%PROJECT_DIR%controller\*.java" "%CLASSES_DIR%\controller\" >nul
xcopy /Y /Q "%PROJECT_DIR%dao\*.java" "%CLASSES_DIR%\dao\" >nul
xcopy /Y /Q "%PROJECT_DIR%model\*.java" "%CLASSES_DIR%\model\" >nul
xcopy /Y /Q "%PROJECT_DIR%util\*.java" "%CLASSES_DIR%\util\" >nul

:: Collect all .java files into a temp list
dir /s /b "%PROJECT_DIR%controller\*.java" "%PROJECT_DIR%dao\*.java" "%PROJECT_DIR%model\*.java" "%PROJECT_DIR%util\*.java" > "%TEMP%\librasys_sources.txt"

"%JAVAC%" -cp "%SERVLET_JAR%" -d "%CLASSES_DIR%" @"%TEMP%\librasys_sources.txt"

if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Compilation failed. Fix the errors above and try again.
    pause
    exit /b 1
)

echo [OK] Compilation successful.
echo.

:: ── Step 2: Deploy to Tomcat ──────────────────────
echo [2/4] Deploying to Tomcat...
echo.

if not exist "%TOMCAT_HOME%" (
    echo [ERROR] Tomcat not found at: %TOMCAT_HOME%
    echo Check TOMCAT_HOME in this script.
    pause
    exit /b 1
)

if exist "%WEBAPP%" (
    echo Removing old deployment...
    rmdir /s /q "%WEBAPP%"
)

xcopy /E /I /Y /Q "%PROJECT_DIR%librasys" "%WEBAPP%\" >nul

if %errorlevel% neq 0 (
    echo [ERROR] Failed to copy files to Tomcat webapps.
    pause
    exit /b 1
)

echo [OK] Deployed to: %WEBAPP%
echo.

:: ── Step 3: Restart Tomcat ────────────────────────
echo [3/4] Restarting Tomcat...
echo.

net stop Tomcat11 >nul 2>&1
timeout /t 3 /nobreak >nul
net start Tomcat11 >nul 2>&1

if %errorlevel% equ 0 (
    echo [OK] Tomcat started successfully.
) else (
    echo [WARN] Could not start Tomcat service automatically.
    echo        Try starting it manually from services.msc
)
echo.

:: ── Step 4: Open Browser ─────────────────────────
echo [4/4] Waiting for Tomcat to initialize...
timeout /t 5 /nobreak >nul

echo.
echo ================================================
echo   DONE - App is running!
echo ================================================
echo.
echo   URL      : http://localhost:8080/LibraSys/
echo   Username : admin
echo   Password : admin123
echo.
echo ================================================
echo.

set /p OPEN="Open in browser? (Y/N): "
if /i "%OPEN%"=="Y" start http://localhost:8080/LibraSys/

echo.
echo Press any key to exit...
pause >nul
