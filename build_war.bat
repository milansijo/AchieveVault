@echo off
setlocal
echo ==============================================
echo Building ROOT.war for Production Deployment
echo ==============================================

set "SRC_DIR=%~dp0"
if "%SRC_DIR:~-1%"=="\" set "SRC_DIR=%SRC_DIR:~0,-1%"
set "BUILD_DIR=%SRC_DIR%\build"
set "APP_NAME=ROOT"
set "LIB_DIR=%SRC_DIR%\src\main\webapp\WEB-INF\lib"

REM Resolve TOMCAT_HOME (default to local install if unset)
if not defined TOMCAT_HOME set "TOMCAT_HOME=C:\Tomcat\apache-tomcat-11.0.18"
set "SERVLET_API=%TOMCAT_HOME%\lib\servlet-api.jar"
if not exist "%SERVLET_API%" (
    echo ERROR: servlet-api.jar not found at "%SERVLET_API%".
    echo Set TOMCAT_HOME to your Apache Tomcat directory and retry.
    exit /b 1
)

REM Resolve javac and jar from JAVA_HOME (or PATH)
if defined JAVA_HOME (
    set "JAVAC=%JAVA_HOME%\bin\javac.exe"
    set "JAR=%JAVA_HOME%\bin\jar.exe"
) else (
    set "JAVAC=javac"
    set "JAR=jar"
)

echo [1/5] Cleaning previous build directory...
if exist "%BUILD_DIR%" rmdir /s /q "%BUILD_DIR%"
if exist "%SRC_DIR%\%APP_NAME%.war" del /f /q "%SRC_DIR%\%APP_NAME%.war"
mkdir "%BUILD_DIR%\WEB-INF\classes"
mkdir "%BUILD_DIR%\WEB-INF\lib"

echo [2/5] Copying web resources...
xcopy "%SRC_DIR%\src\main\webapp\*" "%BUILD_DIR%\" /S /Y /Q > nul
if errorlevel 1 (
    echo ERROR: Failed to copy web resources.
    exit /b 1
)

echo [3/5] Copying library JARs...
xcopy "%LIB_DIR%\*.jar" "%BUILD_DIR%\WEB-INF\lib\" /Y /Q > nul
if errorlevel 1 (
    echo ERROR: Failed to copy library JARs.
    exit /b 1
)

echo [4/5] Compiling Java sources from src\main\java...
dir /s /b "%SRC_DIR%\src\main\java\*.java" > "%SRC_DIR%\sources.txt"
"%JAVAC%" -cp "%SERVLET_API%;%LIB_DIR%\*" -d "%BUILD_DIR%\WEB-INF\classes" @"%SRC_DIR%\sources.txt"
set "COMPILE_RC=%ERRORLEVEL%"
del /f /q "%SRC_DIR%\sources.txt"
if not "%COMPILE_RC%"=="0" (
    echo ERROR: Java compilation failed.
    exit /b %COMPILE_RC%
)

echo [5/5] Packaging %APP_NAME%.war...
pushd "%BUILD_DIR%"
"%JAR%" -cf "%SRC_DIR%\%APP_NAME%.war" *
set "JAR_RC=%ERRORLEVEL%"
popd
if not "%JAR_RC%"=="0" (
    echo ERROR: Failed to package %APP_NAME%.war.
    exit /b %JAR_RC%
)

echo ==============================================
echo Build Complete: %SRC_DIR%\%APP_NAME%.war
echo Upload ROOT.war directly to your server / Elastic Beanstalk.
echo ==============================================
endlocal
