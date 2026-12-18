
@echo off
setlocal

title Flipper Zero ESP32 Port - DIY Build

echo ==========================================
echo       FLIPPER ZERO ESP32 PORT
echo              DIY BUILD
echo ==========================================
echo.

:: ESP-IDF 5.4.1
set "ESP_IDF_DIR=D:\ESP-IDF\.espressif\v5.4.1\esp-idf"
set "IDF_PATH=D:\ESP-IDF\.espressif\v5.4.1\esp-idf"
set "IDF_TOOLS_PATH=D:\ESP-IDF\.espressif"

:: Validate ESP-IDF
if not exist "%IDF_PATH%\export.bat" (
    echo [ERROR] ESP-IDF export.bat tidak ditemukan!
    echo %IDF_PATH%
    pause
    exit /b 1
)

:: Validate repository
if not exist "%~dp0winbuild.py" (
    echo [ERROR] winbuild.py tidak ditemukan!
    pause
    exit /b 1
)

:: Initialize environment
echo [1/3] Initializing ESP-IDF...
call "%IDF_PATH%\export.bat"

if errorlevel 1 (
    echo [ERROR] ESP-IDF initialization failed!
    pause
    exit /b 1
)

:: Environment check
echo.
echo [2/3] Checking environment...
python "%~dp0winbuild.py" check

if errorlevel 1 (
    echo [ERROR] Environment check failed!
    pause
    exit /b 1
)

:: Build
echo.
echo [3/3] Preparing DIY build...

if exist "%~dp0build_diy" (
    rmdir /s /q "%~dp0build_diy"
)

echo Starting compilation...
python "%~dp0winbuild.py" build --board DIY

if errorlevel 1 (
    echo.
    echo [ERROR] BUILD FAILED!
    pause
    exit /b 1
)

echo.
echo ==========================================
echo             BUILD SUCCESS!
echo ==========================================
pause
