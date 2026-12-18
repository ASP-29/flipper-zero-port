
param(
    [string]$Port = "",
    [switch]$Monitor,
    [switch]$BuildOnly,
    [switch]$Clean
)

$ErrorActionPreference = "Stop"

# ==========================================
# PROJECT CONFIGURATION
# ==========================================

$ProjectDir = $PSScriptRoot

$IDFPath = "D:\ESP-IDF\.espressif\v5.4.1\esp-idf"
$IDFToolsPath = "D:\ESP-IDF\.espressif"
$ExportScript = Join-Path $IDFPath "export.ps1"

$Board = "DIY"
$BuildDir = "build_diy"
$IDFTarget = "esp32s3"

# ==========================================
# HEADER
# ==========================================

Write-Host ""
Write-Host "=========================================="
Write-Host " Flipper Zero ESP32 Port - DIY Build"
Write-Host " ESP-IDF Version: 5.4.1"
Write-Host "=========================================="
Write-Host ""

# ==========================================
# CHECK FILES
# ==========================================

if (!(Test-Path $ExportScript)) {
    throw "ESP-IDF export.ps1 tidak ditemukan: $ExportScript"
}

if (!(Test-Path (Join-Path $ProjectDir "CMakeLists.txt"))) {
    throw "CMakeLists.txt tidak ditemukan di folder proyek."
}

# ==========================================
# ENVIRONMENT
# ==========================================

$env:IDF_PATH = $IDFPath
$env:IDF_TOOLS_PATH = $IDFToolsPath

# Force ESP-IDF to use Windows PowerShell 5.1
$env:ESP_IDF_SHELL = "powershell.exe"

Set-Location $ProjectDir

Write-Host "[1/4] ESP-IDF location:"
Write-Host $IDFPath

Write-Host ""
Write-Host "[2/4] ESP-IDF Tools location:"
Write-Host $IDFToolsPath

# ==========================================
# ACTIVATE ESP-IDF
# ==========================================

Write-Host ""
Write-Host "[3/4] Activating ESP-IDF..."



# Activate ESP-IDF
. $ExportScript

if (!(Get-Command idf.py -ErrorAction SilentlyContinue)) {
    throw "idf.py tidak ditemukan setelah aktivasi ESP-IDF."
}

Write-Host ""
Write-Host "Python Version:"
python --version

Write-Host ""
Write-Host "ESP-IDF Version:"
idf.py --version

# ==========================================
# CLEAN
# ==========================================

$BuildPath = Join-Path $ProjectDir $BuildDir

if ($Clean) {
    Write-Host ""
    Write-Host "Cleaning build directory..."

    if (Test-Path $BuildPath) {
        Remove-Item $BuildPath -Recurse -Force
    }
}

# ==========================================
# PORT CHECK
# ==========================================

if (!$BuildOnly -and !$Port) {
    $SerialPorts = @(Get-CimInstance Win32_SerialPort |
        Select-Object -ExpandProperty DeviceID)

    if ($SerialPorts.Count -ne 1) {
        throw "Tidak ditemukan tepat satu serial port. Gunakan -Port COMx."
    }

    $Port = $SerialPorts[0]
}

# ==========================================
# BUILD CONFIGURATION
# ==========================================

Write-Host ""
Write-Host "[4/4] Building DIY firmware..."
Write-Host ""

Write-Host "Board:     $Board ($IDFTarget)"
Write-Host "Build dir: $BuildDir"

if (!$BuildOnly) {
    Write-Host "Port:      $Port"
}

$SdkOptions = "-DSDKCONFIG=$BuildDir/sdkconfig"

# ==========================================
# SET TARGET
# ==========================================

$NinjaFile = Join-Path $BuildPath "build.ninja"

if (!(Test-Path $NinjaFile)) {
    Write-Host ""
    Write-Host "Setting ESP32-S3 target..."

    & idf.py -B $BuildDir $SdkOptions set-target $IDFTarget

    if ($LASTEXITCODE -ne 0) {
        throw "Gagal menjalankan set-target."
    }
}

# ==========================================
# BUILD ONLY
# ==========================================

if ($BuildOnly) {
    & idf.py -B $BuildDir "-DFLIPPER_BOARD=$Board" $SdkOptions reconfigure build

    if ($LASTEXITCODE -ne 0) {
        throw "Firmware build gagal."
    }

    Write-Host ""
    Write-Host "=========================================="
    Write-Host " BUILD COMPLETED"
    Write-Host "=========================================="

    exit 0
}

# ==========================================
# BUILD + FLASH
# ==========================================

& idf.py -B $BuildDir "-DFLIPPER_BOARD=$Board" $SdkOptions -p $Port reconfigure build flash

if ($LASTEXITCODE -ne 0) {
    throw "Build atau flash gagal."
}

# ==========================================
# MONITOR
# ==========================================

if ($Monitor) {
    & idf.py -B $BuildDir $SdkOptions -p $Port monitor

    if ($LASTEXITCODE -ne 0) {
        throw "Serial monitor gagal."
    }
}

Write-Host ""
Write-Host "=========================================="
Write-Host " OPERATION COMPLETED"
Write-Host "=========================================="
