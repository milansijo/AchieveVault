@echo off
echo ==============================================
echo Building AchievementTracker.war for AWS Deployment
echo ==============================================

REM 1. Set environment variables
set "BUILD_DIR=build"
set "APP_NAME=ROOT"

REM 2. Clean previous build
if exist "%BUILD_DIR%" rmdir /s /q "%BUILD_DIR%"
mkdir "%BUILD_DIR%"
mkdir "%BUILD_DIR%\WEB-INF"
mkdir "%BUILD_DIR%\WEB-INF\classes"
mkdir "%BUILD_DIR%\WEB-INF\lib"

REM 3. Copy Web Resources
echo Copying Web Resources...
xcopy "src\main\webapp\*" "%BUILD_DIR%\" /S /Y /Q > nul

REM 4. Copy Library JARs
echo Copying Library JARs...
xcopy "src\main\webapp\WEB-INF\lib\*" "%BUILD_DIR%\WEB-INF\lib\" /Y /Q > nul

REM 5. Compile Java Source Files
echo Compiling Java Source Files...
dir /s /b src\main\java\*.java > sources.txt
javac -d "%BUILD_DIR%\WEB-INF\classes" -cp "C:\Tomcat\apache-tomcat-11.0.18\lib\servlet-api.jar;C:\Tomcat\apache-tomcat-11.0.18\lib\jsp-api.jar;src\main\webapp\WEB-INF\lib\*" @sources.txt
del sources.txt

REM 6. Package as WAR file
echo Packaging %APP_NAME%.war...
cd "%BUILD_DIR%"
"C:\Program Files\Java\jdk-25.0.2\bin\jar.exe" -cvf ..\%APP_NAME%.war * > nul
cd ..

echo ==============================================
echo Build Complete! 
echo Upload the ROOT.war file directly to AWS Elastic Beanstalk.
echo ==============================================
