# ZeroX32 Modular — Flipper Zero ESP32 Port

A Flipper Zero firmware port for the **ZeroX32 Modular**, based on the ESP32-S3. This documentation focuses on the ZeroX32 Modular hardware configuration, components, and GPIO pin mapping.

## Main specifications

| Section | Component / configuration |
|---|---|
| MCU | ESP32-S3-WROOM-1 N16R8 |
| Flash | 16 MB |
| PSRAM | 8 MB Octal PSRAM |
| Display | SH1106 OLED, 128×64, I²C |
| Sub-GHz | CC1101 module, SPI |
| NFC | PN532 module, I²C |
| Storage | microSD slot, dedicated SPI |
| Infrared | Dedicated IR TX and IR RX lines |
| Input | 6 tactile buttons: Up, Down, Left, Right, OK, Back |
| Expansion | External UART header |
| NRF24 | Optional; not installed in the current device configuration |

## Hardware components

Components and modules used or supported by the ZeroX32 Modular board profile:

1. **ESP32-S3-WROOM-1 N16R8** — main controller with 16 MB flash and 8 MB PSRAM.
2. **SH1106 128×64 OLED** — display interface connected through I²C0.
3. **CC1101** — Sub-GHz transceiver connected through SPI2, with two GDO control lines.
4. **PN532** — NFC reader/writer connected through I²C0. It shares the SDA/SCL bus with the OLED but uses a different I²C address.
5. **microSD slot** — application and data storage using a dedicated SPI3 bus.
6. **Infrared TX/RX circuitry** — separate GPIO lines for the IR transmitter and receiver.
7. **Six tactile buttons** — active-LOW navigation inputs with pull-ups.
8. **External UART header** — RX/TX interface for additional devices.
9. **NRF24L01 (optional)** — the board profile provides separate CS and CE lines and shares SPI2. This module is not required for CC1101 or PN532 operation.

> This list describes the components/modules represented by the firmware board profile. The power-supply schematic, resistor values, regulator details, IR driver circuit, and PCB layout are not defined by the firmware configuration files and are therefore not assumed here.

## ZeroX32 Modular pinout

### SPI2 bus — CC1101 and optional NRF24

| Signal | GPIO | Connection |
|---|---:|---|
| SCK | 14 | CC1101, optional NRF24 |
| MOSI | 13 | CC1101, optional NRF24 |
| MISO | 12 | CC1101, optional NRF24 |
| CC1101 CS | 10 | CC1101 chip select |
| CC1101 GDO0 | 11 | CC1101 data/interrupt |
| CC1101 GDO2 | 9 | CC1101 data/interrupt |
| NRF24 CS | 46 | Optional NRF24 chip select |
| NRF24 CE | 3 | Optional NRF24 chip enable |

CC1101 and NRF24 share the SPI clock and data lines, but each device has its own CS line. Only the device currently being accessed should have its CS line asserted.

### I²C0 bus — OLED and PN532

| Signal | GPIO | Connection |
|---|---:|---|
| SDA | 18 | SH1106 and PN532 |
| SCL | 17 | SH1106 and PN532 |
| SH1106 address | 0x3C | Display |
| PN532 address | 0x24 | NFC, 7-bit address |

**The PN532 uses I²C, not SPI.** Connect PN532 SDA to GPIO18 and SCL to GPIO17. These lines are shared with the SH1106 OLED. Both devices can use the same I²C bus because they have different addresses.

Set the PN532 module's interface selector/switch to **I²C**. Do not connect the PN532 CS/SSEL pin to GPIO8 in this configuration. The ZeroX32 profile uses I²C status polling; PN532 IRQ and RST pins are not assigned in this pin map.

### SPI3 bus — dedicated microSD

| Signal | GPIO |
|---|---:|
| CS | 5 |
| SCK | 15 |
| MOSI | 16 |
| MISO | 7 |

The microSD card uses a separate SPI bus from the CC1101. Do not interchange SPI3 pins with the SPI2 bus.

### Infrared

| Function | GPIO |
|---|---:|
| IR TX | 41 |
| IR RX | 42 |

### Navigation buttons

All buttons use **active-LOW** logic (the GPIO is connected to GND when the button is pressed).

| Button | GPIO |
|---|---:|
| Up | 38 |
| Down | 6 |
| Left | 45 |
| Right | 0 |
| OK | 47 |
| Back | 48 |

### External UART

| Function | GPIO |
|---|---:|
| ESP32 RX | 40 |
| ESP32 TX | 39 |

Observe UART signal direction: the device RX connects to the other device's TX, and TX connects to RX. Use 3.3 V logic levels.

## Firmware configuration

**Pinout.txt** is the source of truth for GPIO assignments. **components/furi_hal/boards/board_DIY.h** is a generated file and should not be edited directly as the primary configuration source.

Run the board header generator:

```bash
python tools/gen_diy_board.py
```

The ZeroX32 profile enables:
- SH1106 display over I²C0.
- PN532 over I²C0, sharing the bus with the SH1106.
- CC1101 over SPI2.
- microSD over SPI3.
- Infrared TX/RX.
- Six navigation buttons.

NRF24 support remains optional. If the NRF24 module is not installed, its functions do not need to be used and its CS/CE pins should remain unconnected.

## Build

Requirements:
- ESP-IDF **v5.4.1**.
- Python 3.
- An activated ESP-IDF environment.

Build the ZeroX32 firmware:

```bash
./build_diy.sh
```

On Windows, run the command from a PowerShell terminal with the ESP-IDF environment activated for your local installation.

## Hardware bring-up checklist

1. Set the PN532 interface selector to **I²C**.
2. Connect the OLED and PN532 SDA/SCL lines to GPIO18/GPIO17.
3. Ensure the PN532 has a suitable power supply and shares ground with the ESP32.
4. Verify the CC1101 SPI2 connections: SCK14, MOSI13, MISO12, CS10.
5. Verify the microSD SPI3 connections: SCK15, MOSI16, MISO7, CS5.
6. Check the active-LOW button wiring and the IR TX/RX lines.

If the log reports **PN532 not found**, check the module interface mode, SDA/SCL wiring, power supply, common ground, and I²C address. Successful I²C bus initialization alone does not prove that the PN532 is responding to firmware commands.

## Credits and acknowledgements

This project builds on the work of the open-source Flipper Zero and ESP32 communities. We gratefully acknowledge the following projects and contributors:

- **[Flipper Devices](https://github.com/flipperdevices/flipperzero-firmware)** — the original Flipper Zero firmware, Furi architecture, applications, and foundational code.
- **[Sor3nt](https://github.com/Sor3nt)** — creator and maintainer of the [Flipper Zero ESP32 Port](https://github.com/Sor3nt/Flipper-Zero-ESP32-Port), which is the upstream foundation for this project.
- **Upstream Flipper Zero ESP32 Port contributors** — including **Filip1x3, lifegame1lu111, Ahmadkorhani, RuxaXa, RMNO21, trollmaster419, rawnullbyte**, and everyone else who has contributed code, fixes, testing, documentation, and feedback. See the [upstream contributors graph](https://github.com/Sor3nt/Flipper-Zero-ESP32-Port/graphs/contributors) and [release notes](https://github.com/Sor3nt/Flipper-Zero-ESP32-Port/releases) for the broader attribution history.
- **[Espressif](https://github.com/espressif)** — for ESP-IDF and the ESP32 development ecosystem.
- **[ASP-29 Tech](https://github.com/ASP-29)** — ZeroX32 Modular board adaptation, GPIO mapping, PN532 I²C integration, and project-specific maintenance in this repository.

We also acknowledge all upstream developers, library authors, testers, and community members whose work is included in or has helped improve this project. Their contributions remain subject to their respective original licenses and copyright notices.

If you believe an attribution is missing or needs correction, please open an issue or pull request so it can be updated.

## Implementation reference

The PN532 backend uses the I²C implementation from the [original Sor3nt repository](https://github.com/Sor3nt/Flipper-Zero-ESP32-Port), with the ZeroX32 Modular GPIO mapping defined in **Pinout.txt**. The board configuration uses the same I²C bus for the SH1106 OLED and PN532.
