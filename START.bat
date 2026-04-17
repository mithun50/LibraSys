@echo off
cls
echo ========================
echo LibraSys - Start
echo ========================
echo.

:: Simple deployment
set USER_DESKTOP=%USERPROFILE%\Desktop\LibraSysDeploy
set TOMCAT_HOME=C:\Program Files\Apache Software Foundation\Tomcat 11.0
set WEBAPP=%TOMCAT_HOME%\webapps\LibraSys
set PROJECT_DIR=%~dp0

:: Clean old files
echo 1. Cleaning old files...
del /q *.class 2>nul
del /q *_fixed.java 2>nul
del /q *_final.java 2>nul
del /q deploy*.bat 2>nul
del /q start*.bat 2>nul
del /q stop*.bat 2>nul
del /q *.jar 2>nul
del /q *.md 2>nul
del /q *.html 2>nul
del /q AUTO_START.bat 2>nul
del /q RELIABLE_START.bat 2>nul
del /q WORKING_START.bat 2>nul
del /q QUICK_START.bat 2>nul

echo 2. Deploying to Tomcat...
if exist "%WEBAPP%" rmdir /s /q "%WEBAPP%"
xcopy /E /I /Y "%USER_DESKTOP%" "%WEBAPP%\" >nul

echo 3. Starting MySQL...
net start MySQL80 >nul 2>&1
timeout /t 2 /nobreak >nul

echo 4. Setting database...
"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -e "CREATE DATABASE IF NOT EXISTS librasys;" 2>nul
"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root librasys < "%PROJECT_DIR%librasys.sql" 2>nul

echo 5. Starting Tomcat...
net stop "Apache Tomcat 11.0" >nul 2>&1
timeout /t 3 /nobreak >nul
net start "Apache Tomcat 11.0" >nul 2>&1
timeout /t 10 /nobreak >nul

echo 6. Opening application...
start http://localhost:8080/LibraSys/

echo ========================
echo DONE!
echo ========================
echo.
echo URL: http://localhost:8080/LibraSys/
echo User: admin / admin123
echo.
pause
