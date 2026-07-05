@echo off
echo ==============================================
echo Deploying AchievementTracker to Tomcat...
echo ==============================================

set TOMCAT_HOME=C:\Tomcat\apache-tomcat-11.0.18
set WEBAPP_DIR=%TOMCAT_HOME%\webapps\AchievementTracker
set SRC_DIR=%~dp0
rem Remove trailing slash if present, though Windows handles duplicate slashes fine in paths.
if "%SRC_DIR:~-1%"=="\" set SRC_DIR=%SRC_DIR:~0,-1%
set LIB_DIR=%SRC_DIR%\src\main\webapp\WEB-INF\lib
set CP="%TOMCAT_HOME%\lib\servlet-api.jar;%LIB_DIR%\jakarta.servlet.jsp.jstl-api-3.0.0.jar;%LIB_DIR%\jakarta.servlet.jsp.jstl-3.0.1.jar;%LIB_DIR%\jakarta.mail-2.0.1.jar;%LIB_DIR%\jakarta.activation-2.0.1.jar;%LIB_DIR%\poi-5.2.5.jar;%LIB_DIR%\poi-ooxml-5.2.5.jar;%LIB_DIR%\poi-ooxml-lite-5.2.5.jar;%LIB_DIR%\xmlbeans-5.2.0.jar;%LIB_DIR%\commons-compress-1.25.0.jar;%LIB_DIR%\commons-io-2.15.1.jar;%LIB_DIR%\commons-collections4-4.4.jar;%LIB_DIR%\commons-codec-1.16.0.jar;%LIB_DIR%\commons-math3-3.6.1.jar;%LIB_DIR%\log4j-api-2.22.1.jar;%SRC_DIR%\src\main\java"

echo [1/6] Cleaning old deployment...
if exist "%WEBAPP_DIR%" rmdir /s /q "%WEBAPP_DIR%"
mkdir "%WEBAPP_DIR%\WEB-INF\classes"
mkdir "%WEBAPP_DIR%\WEB-INF\lib"

echo [2/6] Copying Web Resources (JSP, CSS, XML)...
xcopy /E /Y /Q "%SRC_DIR%\src\main\webapp\*" "%WEBAPP_DIR%\"

echo [3/6] Copying Library JARs (JSTL, MySQL Connector)...
xcopy /Y /Q "%LIB_DIR%\*.jar" "%WEBAPP_DIR%\WEB-INF\lib\"

echo [4/6] Creating uploads directory...
if not exist "%WEBAPP_DIR%\uploads" mkdir "%WEBAPP_DIR%\uploads"

echo [5/6] Compiling Java Source Files...
dir /s /b "%SRC_DIR%\src\main\java\*.java" > sources.txt
javac -cp %CP% -d "%WEBAPP_DIR%\WEB-INF\classes" @sources.txt
del sources.txt

echo [6/6] Deployment Summary:
echo   - Web resources copied
echo   - JAR libraries copied to WEB-INF\lib
echo   - Uploads directory created
echo   - Java sources compiled
echo.
echo Ensure MySQL is running with database 'jm_achievement_tracker' created.
echo Import schema: mysql -u root -p jm_achievement_tracker ^< sql\schema.sql

echo ==============================================
echo Deployment Complete!
echo ==============================================
rem pause

