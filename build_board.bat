
@echo off
setlocal EnableExtensions

title Flipper Zero ESP32 Port - DIY Build

:: ============================================================
:: ESP-IDF CONFIGURATION
:: ============================================================

set "ESP_IDF_DIR=D:\ESP-IDF\.espressif\v5.4.1\esp-idf"
set "IDF_PATH=D:\ESP-IDF\.espressif\v5.4.1\esp-idf"
set "IDF_TOOLS_PATH=C:\Users\TUF\.espressif"
set "IDF_PYTHON_ENV_PATH=C:\Users\TUF\.espressif\python_env\idf5.4_py3.11_env"

:: Python 3.11
set "PYTHON_EXE=C:\Users\TUF\AppData\Local\Programs\Python\Python311\python.exe"

:: ============================================================
:: MAIN MENU
:: ============================================================

:MENU
cls
echo.
echo ==========================================
echo       FLIPPER ZERO ESP32 PORT
echo              DIY BUILD
echo ==========================================
echo.
echo  ESP-IDF : 5.4.1
echo  Python  : 3.11
echo.
echo  Select board configuration:
echo.
echo  [1] DIY N16R8 - 16MB Flash / 8MB Octal PSRAM
echo  [2] DIY N8R2  - 8MB Flash / 2MB Quad PSRAM
echo.
echo  [3] Exit
echo.
echo ==========================================
echo.

set "CHOICE="
set /p "CHOICE=Select option (1-3): "

if "%CHOICE%"=="1" (
    set "BOARD=DIY"
    set "BUILD_DIR=build_diy"
    set "BOARD_NAME=DIY N16R8 - 16MB Flash"
    goto START
)

if "%CHOICE%"=="2" (
    set "BOARD=DIY_N8R2"
    set "BUILD_DIR=build_diy_n8r2"
    set "BOARD_NAME=DIY N8R2 - 8MB Flash"
    goto START
)

if "%CHOICE%"=="3" exit /b 0

echo.
echo [ERROR] Invalid selection!
timeout /t 2 >nul
goto MENU


:: ============================================================
:: BUILD PROCESS
:: ============================================================

:START
cls

echo.
echo ==========================================
echo       FLIPPER ZERO ESP32 PORT
echo ==========================================
echo.
echo Board       : %BOARD_NAME%
echo Build folder: %BUILD_DIR%
echo ESP-IDF     : 5.4.1
echo Python      : 3.11
echo.
echo ==========================================
echo.

:: ------------------------------------------------------------
:: STEP 1 - CHECK PYTHON
:: ------------------------------------------------------------

echo [1/5] Checking Python...

if not exist "%PYTHON_EXE%" (
    echo.
    echo [ERROR] Python 3.11 not found!
    echo %PYTHON_EXE%
    pause
    exit /b 1
)

"%PYTHON_EXE%" --version

if errorlevel 1 (
    echo [ERROR] Python execution failed!
    pause
    exit /b 1
)

:: ------------------------------------------------------------
:: STEP 2 - CHECK ESP-IDF
:: ------------------------------------------------------------

echo.
echo [2/5] Checking ESP-IDF...

if not exist "%IDF_PATH%\export.bat" (
    echo.
    echo [ERROR] ESP-IDF export.bat not found!
    echo %IDF_PATH%\export.bat
    pause
    exit /b 1
)

if not exist "%IDF_TOOLS_PATH%\python_env\idf5.4_py3.11_env\Scripts\python.exe" (
    echo.
    echo [ERROR] ESP-IDF Python environment not found!
    echo.
    echo Expected:
    echo %IDF_TOOLS_PATH%\python_env\idf5.4_py3.11_env
    pause
    exit /b 1
)

:: ------------------------------------------------------------
:: STEP 3 - CHECK REPOSITORY
:: ------------------------------------------------------------

echo.
echo [3/5] Checking repository...

if not exist "%~dp0winbuild.py" (
    echo.
    echo [ERROR] winbuild.py not found!
    echo Place this BAT file in repository root.
    pause
    exit /b 1
)

cd /d "%~dp0"

:: ------------------------------------------------------------
:: STEP 4 - INITIALIZE ESP-IDF
:: ------------------------------------------------------------

echo.
echo [4/5] Initializing ESP-IDF 5.4.1...
echo.

call "%IDF_PATH%\export.bat"

if errorlevel 1 (
    echo.
    echo [ERROR] ESP-IDF initialization failed!
    pause
    exit /b 1
)

echo.
echo Checking idf.py...

idf.py --version

if errorlevel 1 (
    echo.
    echo [ERROR] idf.py is not available!
    pause
    exit /b 1
)

:: ------------------------------------------------------------
:: STEP 5 - BUILD
:: ------------------------------------------------------------

echo.
echo [5/5] Preparing build...
echo.

if exist "%BUILD_DIR%" (
    echo Removing previous build directory...
    rmdir /s /q "%BUILD_DIR%"
)

if exist "%BUILD_DIR%" (
    echo [ERROR] Cannot remove build directory!
    pause
    exit /b 1
)

echo.
echo ==========================================
echo             BUILD STARTED
echo ==========================================
echo.
echo Board : %BOARD%
echo Config: sdkconfig.defaults.%BOARD%
echo Output: %BUILD_DIR%
echo.
echo Please wait...
echo.

python "%~dp0winbuild.py" build --board %BOARD%

if errorlevel 1 (
    echo.
    echo ==========================================
    echo               BUILD FAILED!
    echo ==========================================
    echo.
    echo Board: %BOARD_NAME%
    pause
    exit /b 1
)

:: ============================================================
:: BUILD SUCCESS
:: ============================================================

echo.
echo ==========================================
echo             BUILD SUCCESS!
echo ==========================================
echo.
echo Board       : %BOARD_NAME%
echo Build folder: %BUILD_DIR%
echo.
echo Firmware output:
echo %~dp0%BUILD_DIR%
echo.
echo ==========================================

pause
exit /b 0
s