@echo off
cls
echo =========================================
echo LibraSys - Simple Working Start
echo =========================================
echo.

:: Get project directory
set PROJECT_DIR=%~dp0

:: Clean files
echo Cleaning up unwanted files...
del /q *.class 2>nul
del /q *_fixed.java 2>nul
del /q *_final.java 2>nul
del /q deploy*.bat 2>nul
del /q start*.bat 2>nul
del /q stop*.bat 2>nul
del /q simple-test.html 2>nul
del /q TESTING_GUIDE.md 2>nul
del /q QUICK_TEST_GUIDE.md 2>nul
del /q DEPLOYMENT_INSTRUCTIONS.md 2>nul
del /q librasys 2>nul
del /q servlet-api.jar 2>nul
del /q mysql-connector.jar 2>nul
del /q README_LibraSys.md 2>nul
del /q AUTO_START.bat 2>nul
del /q QUICK_START.bat 2>nul
del /q START_LIBRASYS.bat 2>nul
del /q deploy_final_working.bat 2>nul
del /q deploy_corrected.bat 2>nul
del /q deploy_fixed.bat 2>nul
del /q deploy_final.bat 2>nul
del /q start_mysql.bat 2>nul
del /q start_tomcat.bat 2>nul
del /q stop_servers.bat 2>nul
del /q DEPLOYMENT_INSTRUCTIONS.md 2>nul
echo Cleanup done
echo.

:: Find Tomcat
echo Finding Tomcat...
set TOMCAT_FOUND=0
if exist "C:\Program Files\Apache Software Foundation\Tomcat 11.0" (
    set "TOMCAT_HOME=C:\Program Files\Apache Software Foundation\Tomcat 11.0"
    set TOMCAT_FOUND=1
)
if exist "C:\Program Files (x86)\Apache Software Foundation\Tomcat 11.0" (
    set "TOMCAT_HOME=C:\Program Files (x86)\Apache Software Foundation\Tomcat 11.0"
    set TOMCAT_FOUND=1
)
if exist "C:\Program Files\Apache Software Foundation\Tomcat 10.0" (
    set "TOMCAT_HOME=C:\Program Files\Apache Software Foundation\Tomcat 10.0"
    set TOMCAT_FOUND=1
)
if exist "C:\Program Files (x86)\Apache Software Foundation\Tomcat 10.0" (
    set "TOMCAT_HOME=C:\Program Files (x86)\Apache Software Foundation\Tomcat 10.0"
    set TOMCAT_FOUND=1
)

if %TOMCAT_FOUND%==0 (
    echo ERROR: Tomcat not found
    pause
    exit /b 1
)

echo Tomcat found at: %TOMCAT_HOME%
set "WEBAPP=%TOMCAT_HOME%\webapps\LibraSys"
echo.

:: Check deployment package
echo Checking deployment package...
set "DESKTOP_DEPLOY=%USERPROFILE%\Desktop\LibraSysDeploy"
if not exist "%DESKTOP_DEPLOY%" (
    echo ERROR: Deployment package not found
    echo Expected: %DESKTOP_DEPLOY%
    pause
    exit /b 1
)

echo Deployment package found
echo.

:: Deploy to Tomcat
echo Deploying to Tomcat...
if exist "%WEBAPP%" (
    rmdir /s /q "%WEBAPP%"
    timeout /t 1 /nobreak >nul
)

xcopy /E /I /Y "%DESKTOP_DEPLOY%" "%WEBAPP%\" >nul
echo Deployment complete
echo.

:: MySQL Setup
echo Setting up MySQL...
set "MYSQL_BIN="
if exist "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" set "MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin"
if exist "C:\Program Files (x86)\MySQL\MySQL Server 8.0\bin\mysql.exe" set "MYSQL_BIN=C:\Program Files (x86)\MySQL\MySQL Server 8.0\bin"

if "%MYSQL_BIN%"=="" (
    echo MySQL not found, skipping database setup
    goto :tomcat_only
)

echo MySQL found at: %MYSQL_BIN%

:: Start MySQL
echo Starting MySQL...
net start MySQL80 >nul 2>&1
if errorlevel 1 (
    net start MySQL >nul 2>&1
)

timeout /t 2 /nobreak >nul

:: Setup database
echo Creating database...
"%MYSQL_BIN%\mysql.exe" -u root -e "CREATE DATABASE IF NOT EXISTS librasys;" 2>nul
"%MYSQL_BIN%\mysql.exe" -u root librasys < "%PROJECT_DIR%librasys.sql" 2>nul
echo Database setup complete
echo.

:tomcat_only

:: Start Tomcat
echo Starting Tomcat...
net stop "Apache Tomcat 11.0" >nul 2>&1
if errorlevel 1 (
    net stop Tomcat >nul 2>&1
)

timeout /t 3 /nobreak >nul

net start "Apache Tomcat 11.0" >nul 2>&1
if errorlevel 1 (
    net start Tomcat >nul 2>&1
)

echo Waiting for Tomcat to start...
timeout /t 10 /nobreak >nul

:: Final
echo =========================================
echo READY!
echo =========================================
echo.
echo Application: http://localhost:8080/LibraSys/
echo.
echo Login:
echo   Username: admin
echo   Password: admin123
echo.
echo Opening browser...
start http://localhost:8080/LibraSys/
echo.
echo =========================================
pause
