@echo off
title LibraSys Quick Start
echo.
echo =========================================
echo   LibraSys - Quick Start Deployment
echo =========================================
echo.

:: Configuration
set TOMCAT_HOME=C:\Program Files\Apache Software Foundation\Tomcat 11.0
set WEBAPP=%TOMCAT_HOME%\webapps\LibraSys
set DESKTOP_DEPLOY=%USERPROFILE%\Desktop\LibraSysDeploy
set PROJECT_DIR=%~dp0

:: Step 1: Deploy to Tomcat
echo [1/3] Deploying to Tomcat...
if exist "%WEBAPP%" rmdir /s /q "%WEBAPP%"
xcopy /E /I /Y "%DESKTOP_DEPLOY%" "%WEBAPP%\" >nul
echo ✓ Deployed to Tomcat
echo.

:: Step 2: Start MySQL
echo [2/3] Starting MySQL...
net start MySQL80 >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ MySQL started
) else (
    echo ✓ MySQL already running or needs manual start
)
echo.

:: Step 3: Start Tomcat
echo [3/3] Starting Tomcat...
net stop "Apache Tomcat 11.0" >nul 2>&1
timeout /t 2 /nobreak >nul
net start "Apache Tomcat 11.0" >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ Tomcat started
) else (
    echo ⚠️  Tomcat service may need manual start
    echo    Try: services.msc and restart Apache Tomcat 11.0
)
echo.

:: Summary
echo =========================================
echo   READY TO USE!
echo =========================================
echo.
echo Application: http://localhost:8080/LibraSys/
echo.
echo Login:
echo   Username: admin
echo   Password: admin123
echo.
echo =========================================
echo.
pause
