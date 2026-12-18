#!/usr/bin/env python3
'''Generate board_DIY.h from Pinout.txt for the ZeroX32 Modular PCB.'''

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCE = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "Pinout.txt"
OUTPUT = ROOT / "components/furi_hal/boards/board_DIY.h"

REQUIRED = [
    "SPI_SCK", "SPI_MOSI", "SPI_MISO",
    "I2C_SDA", "I2C_SCL",
    "EXT_RX", "EXT_TX",
    "SD_CS", "SD_SPI_SCK", "SD_SPI_MOSI", "SD_SPI_MISO",
    "CC1101_CS", "CC1101_GDO0", "CC1101_GDO2",
    "NRF24_CS", "NRF24_CE",
    "IR_TX", "IR_RX",
    "BTN_UP", "BTN_DOWN", "BTN_LEFT",
    "BTN_RIGHT", "BTN_OK", "BTN_BACK",
]

# GPIO35 is allowed only for the tested BTN_DOWN assignment on this PCB.
# PSRAM must remain disabled in sdkconfig.defaults.DIY.
RESERVED = {
    19, 20, 26, 27, 28, 29, 30, 31, 32,
    33, 34, 35, 36, 37, 43, 44,
}
RESERVED_ALLOWED = {35: "BTN_DOWN"}

# Strapping GPIOs are permitted only for their existing PCB functions.
# Verify reset-time electrical levels on the physical board.
STRAPPING_ALLOWED = {
    0: "BTN_RIGHT",
    3: "NRF24_CE",
    45: "BTN_LEFT",
    46: "NRF24_CS",
}


def fail(message):
    sys.exit("Pinout error: " + message)


pins = {}
for line_no, raw in enumerate(SOURCE.read_text(encoding="utf-8").splitlines(), 1):
    line = raw.split("#", 1)[0].strip()
    if not line:
        continue
    match = re.fullmatch(r"([A-Z0-9_]+)\s*=\s*(-?\d+)", line)
    if not match:
        fail(f"{SOURCE.name}:{line_no}: invalid line: {raw}")
    name, value_text = match.groups()
    value = int(value_text)
    if name in pins:
        fail(f"{name} is defined more than once")
    if value < -1 or value > 48:
        fail(f"{name}={value}: invalid GPIO")
    if value in RESERVED and RESERVED_ALLOWED.get(value) != name:
        fail(f"{name}=GPIO{value}: reserved for flash/PSRAM/USB/UART")
    if value in STRAPPING_ALLOWED and STRAPPING_ALLOWED[value] != name:
        fail(f"{name}=GPIO{value}: strapping GPIO is only allowed for {STRAPPING_ALLOWED[value]}")
    pins[name] = value

missing = [name for name in REQUIRED if name not in pins]
if missing:
    fail("missing definitions: " + ", ".join(missing))


def check_unique(signal_names):
    used = {}
    for name in signal_names:
        value = pins[name]
        if value < 0:
            continue
        if value in used:
            fail(f"{name} and {used[value]} both use GPIO{value}")
        used[value] = name


# NRF24 shares SPI2 clock/data with CC1101; its CS/CE are separate GPIOs.
check_unique([
    "SPI_SCK", "SPI_MOSI", "SPI_MISO",
    "SD_SPI_SCK", "SD_SPI_MOSI", "SD_SPI_MISO",
    "I2C_SDA", "I2C_SCL", "EXT_RX", "EXT_TX", "SD_CS",
    "CC1101_CS", "CC1101_GDO0", "CC1101_GDO2",
    "NRF24_CS", "NRF24_CE", "IR_TX", "IR_RX",
    "BTN_UP", "BTN_DOWN", "BTN_LEFT", "BTN_RIGHT", "BTN_OK", "BTN_BACK",
])


def gpio(name):
    value = pins[name]
    return "UINT16_MAX" if value < 0 else str(value)


header = f'''/* AUTO-GENERATED from Pinout.txt. DO NOT EDIT. */
#pragma once
#include <stdint.h>

/* Board identity */
#define BOARD_NAME "ZeroX32 Modular"
#define BOARD_ID "zerox32-modular"
#define BOARD_TARGET "esp32s3"
#define BOARD_PORTED_APPS_SUPPORTED 1

/* Buttons: active LOW; PCB uses OneButton / INPUT_PULLUP */
#define BOARD_PIN_BTN_UP     {gpio("BTN_UP")}
#define BOARD_PIN_BTN_DOWN   {gpio("BTN_DOWN")}
#define BOARD_PIN_BTN_LEFT   {gpio("BTN_LEFT")}
#define BOARD_PIN_BTN_RIGHT  {gpio("BTN_RIGHT")}
#define BOARD_PIN_BTN_OK     {gpio("BTN_OK")}
#define BOARD_PIN_BTN_BACK   {gpio("BTN_BACK")}
#define BOARD_PIN_BUTTON_BOOT BOARD_PIN_BTN_OK
#define BOARD_PIN_BUTTON_KEY  BOARD_PIN_BTN_BACK
#define BOARD_PIN_BUTTON_UP   BOARD_PIN_BTN_UP
#define BOARD_PIN_BUTTON_DOWN BOARD_PIN_BTN_DOWN
#define BOARD_PIN_BUTTON_LEFT BOARD_PIN_BTN_LEFT
#define BOARD_PIN_BUTTON_RIGHT BOARD_PIN_BTN_RIGHT
#define BOARD_PIN_ENCODER_BTN BOARD_PIN_BTN_OK

/* External GPIO header UART */
#define BOARD_PIN_EXT_RX {gpio("EXT_RX")}
#define BOARD_PIN_EXT_TX {gpio("EXT_TX")}

/* No battery ADC / fuel gauge configured */
#define BOARD_PIN_BATTERY_ADC UINT16_MAX
#define BOARD_PIN_PWR_EN UINT16_MAX

/* SH1106 OLED: I2C0, 128x64 */
#define BOARD_DISPLAY_SH1106 1
#define BOARD_DISPLAY_I2C_PORT I2C_NUM_0
#define BOARD_DISPLAY_I2C_ADDR 0x3C
#define BOARD_DISPLAY_I2C_FREQ_HZ 400000
#define BOARD_PIN_DISPLAY_SDA {gpio("I2C_SDA")}
#define BOARD_PIN_DISPLAY_SCL {gpio("I2C_SCL")}
#define BOARD_PIN_DISPLAY_RST -1
#define BOARD_LCD_H_RES 128
#define BOARD_LCD_V_RES 64
#define BOARD_LCD_FG_COLOR 0xFFFF
#define BOARD_LCD_BG_COLOR 0x0000
#define BOARD_HAS_DISPLAY_BACKLIGHT 0

/* No SPI LCD */
#define BOARD_PIN_LCD_MOSI UINT16_MAX
#define BOARD_PIN_LCD_SCLK UINT16_MAX
#define BOARD_PIN_LCD_DC UINT16_MAX
#define BOARD_PIN_LCD_CS UINT16_MAX
#define BOARD_PIN_LCD_RST UINT16_MAX
#define BOARD_PIN_LCD_BL UINT16_MAX
#define BOARD_LCD_BL_ACTIVE_LOW false

/* SPI2: internal CC1101 and external GPIO header / optional NRF24 */
#define BOARD_PIN_CC1101_SCK {gpio("SPI_SCK")}
#define BOARD_PIN_CC1101_MOSI {gpio("SPI_MOSI")}
#define BOARD_PIN_CC1101_MISO {gpio("SPI_MISO")}
#define BOARD_PIN_CC1101_CSN {gpio("CC1101_CS")}
#define BOARD_PIN_CC1101_GDO0 {gpio("CC1101_GDO0")}
#define BOARD_PIN_CC1101_GDO2 {gpio("CC1101_GDO2")}
#define BOARD_PIN_CC1101_SW1 UINT16_MAX
#define BOARD_PIN_CC1101_SW0 UINT16_MAX
#define BOARD_CC1101_SPI_SHARED 1

/* Optional external NRF24 shares SPI2 clock/data with CC1101 */
#define BOARD_PIN_NRF24_SCK BOARD_PIN_CC1101_SCK
#define BOARD_PIN_NRF24_MOSI BOARD_PIN_CC1101_MOSI
#define BOARD_PIN_NRF24_MISO BOARD_PIN_CC1101_MISO
#define BOARD_PIN_NRF24_CSN {gpio("NRF24_CS")}
#define BOARD_PIN_NRF24_CE {gpio("NRF24_CE")}
#define BOARD_HAS_NRF24 1

/* MicroSD: dedicated SPI3 bus */
#define BOARD_SD_BUS_NOT_SHARED 1
#define BOARD_SD_SPI_HOST SPI3_HOST
#define BOARD_SD_SPI_FREQ_KHZ 20000
#define BOARD_PIN_SD_CS {gpio("SD_CS")}
#define BOARD_PIN_SD_SCK {gpio("SD_SPI_SCK")}
#define BOARD_PIN_SD_MOSI {gpio("SD_SPI_MOSI")}
#define BOARD_PIN_SD_MISO2 {gpio("SD_SPI_MISO")}
#define BOARD_PIN_SD_MISO {gpio("SD_SPI_MISO")}

/* Touchscreen not installed */
#define BOARD_PIN_TOUCH_SCL UINT16_MAX
#define BOARD_PIN_TOUCH_SDA UINT16_MAX
#define BOARD_PIN_TOUCH_RST UINT16_MAX
#define BOARD_PIN_TOUCH_INT UINT16_MAX
#define BOARD_TOUCH_I2C_ADDR 0
#define BOARD_TOUCH_I2C_PORT I2C_NUM_0
#define BOARD_TOUCH_I2C_FREQ_HZ 0
#define BOARD_TOUCH_I2C_TIMEOUT 0
#define BOARD_HAS_TOUCH 0

/* PN532: I2C0 shared with SH1106; polling, no IRQ/RST */
#define BOARD_PIN_NFC_SDA {gpio("I2C_SDA")}
#define BOARD_PIN_NFC_SCL {gpio("I2C_SCL")}
#define BOARD_PIN_NFC_TX UINT16_MAX
#define BOARD_PIN_NFC_RX UINT16_MAX
#define BOARD_NFC_I2C_PORT I2C_NUM_0

/* Infrared */
#define BOARD_PIN_IR_TX {gpio("IR_TX")}
#define BOARD_PIN_IR_RX {gpio("IR_RX")}

/* Feature flags */
#define BOARD_HAS_ENCODER 0
#define BOARD_HAS_SD_CARD 1
#define BOARD_HAS_BLE 1
#define BOARD_HAS_RGB_LED 0
#define BOARD_HAS_VIBRO 0
#define BOARD_HAS_SPEAKER 0
#define BOARD_HAS_IR 1
#define BOARD_HAS_IBUTTON 0
#define BOARD_HAS_RFID 0
#define BOARD_HAS_NFC 1
#define BOARD_HAS_SUBGHZ 1
#define BOARD_HAS_MIC 0
#define BOARD_HAS_USB_UART_BRIDGE 0
#define BOARD_USB_UART_RTS_GPIO -1
#define BOARD_USB_UART_DTR_GPIO -1
#define BOARD_USB_UART_DE_RE_GPIO -1
#define BOARD_PIN_SPEAKER_BCLK UINT16_MAX
#define BOARD_PIN_SPEAKER_WCLK UINT16_MAX
#define BOARD_PIN_SPEAKER_DOUT UINT16_MAX
#define BOARD_PIN_RFID_RX UINT16_MAX
#define BOARD_PIN_RFID_TX UINT16_MAX
#define BOARD_RFID_UART_NUM 1

/* Power service fallback values */
#define FURI_HAL_POWER_VIRTUAL_CAPACITY_MAH (500U)
#define BQ25896_CHARGE_LIMIT 1024
#define BQ27220_ADDR 0x55
'''

OUTPUT.parent.mkdir(parents=True, exist_ok=True)
OUTPUT.write_text(header, encoding="utf-8")
print("Generated:", OUTPUT)
