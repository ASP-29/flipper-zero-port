
#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================
# ESP-IDF 5.4.1 CONFIGURATION
# ==========================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

IDF_PATH="/d/ESP-IDF/.espressif/v5.4.1/esp-idf"
IDF_TOOLS_PATH="/d/ESP-IDF/.espressif"
ESP_IDF_EXPORT_SCRIPT="$IDF_PATH/export.sh"

# ==========================================
# CHECK INSTALLATION
# ==========================================

echo
echo "=========================================="
echo " Flipper Zero ESP32 Port - DIY Build"
echo " ESP-IDF Version: 5.4.1"
echo "=========================================="
echo

if [[ ! -f "$ESP_IDF_EXPORT_SCRIPT" ]]; then
    echo "[ERROR] ESP-IDF export.sh tidak ditemukan:"
    echo "$ESP_IDF_EXPORT_SCRIPT"
    exit 1
fi

if [[ ! -f "$PROJECT_DIR/build_diy.sh" ]]; then
    echo "[ERROR] build_diy.sh tidak ditemukan!"
    exit 1
fi

# ==========================================
# SET ENVIRONMENT
# ==========================================

export IDF_PATH
export IDF_TOOLS_PATH
export ESP_IDF_EXPORT_SCRIPT

cd "$PROJECT_DIR"

echo "[1/4] ESP-IDF location:"
echo "$IDF_PATH"

echo
echo "[2/4] ESP-IDF Tools location:"
echo "$IDF_TOOLS_PATH"

# ==========================================
# ACTIVATE ESP-IDF
# ==========================================

echo
echo "[3/4] Activating ESP-IDF..."

source "$ESP_IDF_EXPORT_SCRIPT"

if [[ -z "${IDF_PYTHON_ENV_PATH:-}" ]]; then
    echo "[ERROR] IDF_PYTHON_ENV_PATH belum terdeteksi."
    exit 1
fi

echo
echo "Python Environment:"
echo "$IDF_PYTHON_ENV_PATH"

echo
echo "Python Version:"
python --version

echo
echo "ESP-IDF Version:"
idf.py --version

# ==========================================
# BUILD FIRMWARE
# ==========================================

echo
echo "[4/4] Building DIY firmware..."
echo

bash "$PROJECT_DIR/build_diy.sh" --build-only

echo
echo "=========================================="
echo " BUILD COMPLETED"
echo "=========================================="
