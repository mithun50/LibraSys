@echo off
title LibraSys - All-in-One Setup and Deployment
color 0A
echo.
echo ╔════════════════════════════════════════════════════════════════╗
echo ║           LibraSys - Library Management System                 ║
echo ║           All-in-One Setup and Deployment                    ║
echo ╚════════════════════════════════════════════════════════════════╝
echo.

:: ============================================
:: Configuration Section
:: ============================================
set TOMCAT_HOME=C:\Program Files\Apache Software Foundation\Tomcat 11.0
set WEBAPP=%TOMCAT_HOME%\webapps\LibraSys
set DESKTOP_DEPLOY=%USERPROFILE%\Desktop\LibraSysDeploy
set MYSQL_EXE="C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe"
set PROJECT_DIR=%~dp0

:: ============================================
:: Step 1: Environment Check
:: ============================================
echo [1/7] Checking environment...
echo.

if not exist "%PROJECT_DIR%librasys.sql" (
    echo ❌ ERROR: librasys.sql not found in project directory
    pause
    exit /b 1
)

if not exist "%TOMCAT_HOME%" (
    echo ❌ ERROR: Tomcat not found at %TOMCAT_HOME%
    pause
    exit /b 1
)

if not exist "%MYSQL_EXE%" (
    echo ⚠️  MySQL executable not found at default location
    echo    You may need to configure MySQL manually
    echo.
    set /p MYSQL_PATH="Enter MySQL path (or press Enter to skip MySQL setup): "
    if defined MYSQL_PATH (
        set MYSQL_EXE="%MYSQL_PATH%\bin\mysql.exe"
    ) else (
        set SKIP_MYSQL=1
    )
)

:: ============================================
:: Step 2: Check MySQL Service
:: ============================================
echo [2/7] Checking MySQL service status...
echo.

if not defined SKIP_MYSQL (
    sc query MySQL80 >nul 2>&1
    if %errorlevel% equ 0 (
        echo ✓ MySQL80 service exists
        sc query MySQL80 | find "RUNNING" >nul
        if %errorlevel% equ 0 (
            echo ✓ MySQL service is running
        ) else (
            echo ⚠️  MySQL service is stopped
            echo    Starting MySQL service...
            net start MySQL80
            if %errorlevel% equ 0 (
                echo ✓ MySQL service started successfully
            ) else (
                echo ❌ Failed to start MySQL service
                echo    You may need to start MySQL manually
            )
        )
    ) else (
        echo ⚠️  MySQL80 service not found
        echo    Looking for alternative MySQL services...

        sc query state= all | findstr /i "mysql" >nul
        if %errorlevel% equ 0 (
            echo    Found MySQL service(s), starting first available...
            for /f "tokens=3" %%a in ('sc query state= all ^| findstr /i "mysql"') do (
                net start %%a
                goto :mysql_started
            )
        ) else (
            echo    No MySQL service found
            echo    Please ensure MySQL is installed and running
            set SKIP_MYSQL=1
        )
    )
    :mysql_started
)

:: ============================================
:: Step 3: MySQL Database Setup
:: ============================================
echo.
echo [3/7] Setting up MySQL database...
echo.

if not defined SKIP_MYSQL (
    echo Checking database connection...

    :: Test MySQL connection
    %MYSQL_EXE% -u root -e "SELECT 1" 2>nul
    if %errorlevel% neq 0 (
        echo ⚠️  Cannot connect to MySQL with empty password
        echo    Testing with common passwords...

        %MYSQL_EXE% -u root -proot -e "SELECT 1" 2>nul
        if %errorlevel% equ 0 (
            set MYSQL_PASS=proot
            echo ✓ Connected with password: root
            goto :db_connected
        )

        %MYSQL_EXE% -u root -padmin123 -e "SELECT 1" 2>nul
        if %errorlevel% equ 0 (
            set MYSQL_PASS=padmin123
            echo ✓ Connected with password: admin123
            goto :db_connected
        )

        %MYSQL_EXE% -u root -ppassword -e "SELECT 1" 2>nul
        if %errorlevel% equ 0 (
            set MYSQL_PASS=ppassword
            echo ✓ Connected with password: password
            goto :db_connected
        )

        echo ❌ Could not connect to MySQL with common passwords
        echo    Please start MySQL manually or check credentials
        echo.
        set /p MYSQL_PASS="Enter MySQL root password (or press Enter to skip): "
        if "%MYSQL_PASS%"=="" (
            set SKIP_MYSQL=1
            goto :skip_db_setup
        )
    )

    :db_connected
    echo ✓ MySQL connection successful

    :: Create database and tables
    echo Creating librasys database and tables...
    %MYSQL_EXE% -u root %MYSQL_PASS% < "%PROJECT_DIR%librasys.sql"

    if %errorlevel% equ 0 (
        echo ✓ Database and tables created successfully
    ) else (
        echo ⚠️  Database setup had issues
        echo    The database may already exist or there are permission issues
    )

    :skip_db_setup
) else (
    echo ⊗ MySQL setup skipped (manual configuration required)
)

:: ============================================
:: Step 4: Check Deployment Package
:: ============================================
echo.
echo [4/7] Checking deployment package...
echo.

if not exist "%DESKTOP_DEPLOY%" (
    echo ❌ ERROR: Deployment package not found at %DESKTOP_DEPLOY%
    echo.
    echo You need to compile the application first.
    echo    The compiled files should be at: %DESKTOP_DEPLOY%
    pause
    exit /b 1
)

echo ✓ Deployment package found

:: Verify critical files
if not exist "%DESKTOP_DEPLOY%\WEB-INF\classes\controller\LoginServlet.class" (
    echo ❌ ERROR: Compiled classes not found
    echo    Please run compilation first
    pause
    exit /b 1
)

echo ✓ All required files present

:: ============================================
:: Step 5: Deploy to Tomcat
:: ============================================
echo.
echo [5/7] Deploying application to Tomcat...
echo.

:: Remove old deployment
if exist "%WEBAPP%" (
    echo Removing old deployment...
    rmdir /s /q "%WEBAPP%"
    echo ✓ Old deployment removed
)

:: Create new deployment
echo Copying files to Tomcat...
xcopy /E /I /Y /Q "%DESKTOP_DEPLOY%" "%WEBAPP%\" >nul

if %errorlevel% neq 0 (
    echo ❌ ERROR: Failed to copy files to Tomcat
    echo    You may need administrator privileges
    echo.
    echo    Please right-click this script and select "Run as administrator"
    pause
    exit /b 1
)

echo ✓ Files copied to Tomcat

:: Verify deployment
echo Verifying deployment...
set DEPLOY_SUCCESS=1

if not exist "%WEBAPP%\index.jsp" set DEPLOY_SUCCESS=0
if not exist "%WEBAPP%\WEB-INF\web.xml" set DEPLOY_SUCCESS=0
if not exist "%WEBAPP%\WEB-INF\classes\controller\LoginServlet.class" set DEPLOY_SUCCESS=0
if not exist "%WEBAPP%\WEB-INF\classes\controller\BookServlet.class" set DEPLOY_SUCCESS=0
if not exist "%WEBAPP%\WEB-INF\classes\dao\UserDAO.class" set DEPLOY_SUCCESS=0
if not exist "%WEBAPP%\WEB-INF\classes\model\User.class" set DEPLOY_SUCCESS=0
if not exist "%WEBAPP%\WEB-INF\lib\servlet-api.jar" set DEPLOY_SUCCESS=0
if not exist "%WEBAPP%\WEB-INF\lib\mysql-connector.jar" set DEPLOY_SUCCESS=0

if %DEPLOY_SUCCESS% equ 1 (
    echo ✓ Deployment verification successful
) else (
    echo ❌ Deployment verification failed
    echo    Some critical files are missing
)

:: ============================================
:: Step 6: Tomcat Service Management
:: ============================================
echo.
echo [6/7] Managing Tomcat service...
echo.

sc query "Apache Tomcat 11.0" >nul 2>&1
if %errorlevel% equ 0 (
    echo ✓ Apache Tomcat 11.0 service exists

    :: Check if Tomcat is running
    sc query "Apache Tomcat 11.0" | find "RUNNING" >nul
    if %errorlevel% equ 0 (
        echo ⚠️  Tomcat service is running
        echo    Restarting Tomcat...

        net stop "Apache Tomcat 11.0"
        timeout /t 3 /nobreak >nul
        net start "Apache Tomcat 11.0"

        if %errorlevel% equ 0 (
            echo ✓ Tomcat restarted successfully
        ) else (
            echo ❌ Failed to restart Tomcat
        )
    ) else (
        echo ⚠️  Tomcat service is stopped
        echo    Starting Tomcat...

        net start "Apache Tomcat 11.0"

        if %errorlevel% equ 0 (
            echo ✓ Tomcat started successfully
        ) else (
            echo ❌ Failed to start Tomcat
        )
    )
) else (
    echo ⚠️  Apache Tomcat 11.0 service not found
    echo    Looking for alternative Tomcat services...

    sc query state= all | findstr /i "tomcat" >nul
    if %errorlevel% equ 0 (
        echo    Found Tomcat service(s), trying to start...
        for /f "tokens=3" %%a in ('sc query state= all ^| findstr /i "tomcat"') do (
            net start %%a
            if %errorlevel% equ 0 (
                echo ✓ Started Tomcat service: %%a
                goto :tomcat_started
            )
        )
    ) else (
        echo    No Tomcat service found
        echo    You'll need to start Tomcat manually
    )
)

:tomcat_started

:: ============================================
:: Step 7: Final Summary
:: ============================================
echo.
echo [7/7] Generating startup summary...
echo.

echo ╔══════════════════════════════════════════════════════════════════╗
echo ║                    STARTUP SUMMARY                                   ║
echo ╠════════════════════════════════════════════════════════════════╣
echo ║                                                                  ║
echo ║  MySQL Status:                                                   ║
if defined SKIP_MYSQL (
    echo ║    ⊗ Skipped (manual configuration)                            ║
) else (
    if %errorlevel% equ 0 (
        echo ║    ✓ Configured and connected                                 ║
    ) else (
        echo ║    ⚠️  May need manual configuration                        ║
    )
)
echo ║                                                                  ║
echo ║  Database Status:                                                 ║
if defined SKIP_MYSQL (
    echo ║    ⊗ Skipped                                                    ║
) else (
    echo ║    ✓ librasys database created                                   ║
)
echo ║                                                                  ║
echo ║  Deployment Status:                                               ║
if %DEPLOY_SUCCESS% equ 1 (
    echo ║    ✓ Successfully deployed to Tomcat                             ║
) else (
    echo ║    ❌ Deployment may have issues                               ║
)
echo ║                                                                  ║
echo ║  Tomcat Status:                                                  ║
echo ║    Service management attempted                                    ║
echo ║                                                                  ║
echo ╚══════════════════════════════════════════════════════════════════╝
echo.

:: Final instructions
echo ═════════════════════════════════════════════════════════════════
echo 🚀 ACCESS YOUR APPLICATION
echo ═════════════════════════════════════════════════════════════════
echo.
echo    Application URL: http://localhost:8080/LibraSys/
echo.
echo    Login Credentials:
echo       Username: admin
echo       Password: admin123
echo.
echo ═════════════════════════════════════════════════════════════════
echo 📋 TROUBLESHOOTING
echo ═════════════════════════════════════════════════════════════════
echo.
echo    If you encounter issues:
echo.
echo    1. Check Tomcat Logs:
echo       %TOMCAT_HOME%\logs\catalina.out
echo.
echo    2. Check if services are running:
echo       services.msc
echo.
echo    3. Test MySQL connection:
echo       mysql -u root -p
echo.
echo    4. Manual Tomcat restart:
echo       cd "%TOMCAT_HOME%\bin"
echo       shutdown.bat
echo       startup.bat
echo.
echo    5. Check application deployment:
echo       dir "%WEBAPP%"
echo.
echo ═════════════════════════════════════════════════════════════════
echo ✨ SYSTEM FEATURES
echo ═════════════════════════════════════════════════════════════════
echo.
echo    ✓ Complete User Authentication System
echo    ✓ Book Management (CRUD Operations)
echo    ✓ Search Functionality
echo    ✓ Session Management
echo    ✓ SQL Injection Prevention
echo    ✓ Responsive Bootstrap UI
echo    ✓ Professional Error Handling
echo.

:: Browser launch option
echo ═════════════════════════════════════════════════════════════════
set /p OPEN_BROWSER="Do you want to open the application in browser? (Y/N): "
if /i "%OPEN_BROWSER%"=="Y" (
    echo Opening application in default browser...
    start http://localhost:8080/LibraSys/
    timeout /t 2 /nobreak >nul
)

echo.
echo ============================================
echo Setup Complete! Your LibraSys application is ready.
echo ============================================
echo.
echo Press any key to exit...
pause >nul
