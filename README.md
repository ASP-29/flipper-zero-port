# ZeroX32 Modular — Flipper Zero ESP32 Port

Firmware port Flipper Zero untuk perangkat **ZeroX32 Modular** berbasis ESP32-S3. Dokumentasi ini khusus untuk konfigurasi hardware ZeroX32 Modular; T-Embed dan board lain bukan target panduan ini.

## Spesifikasi utama

| Bagian | Komponen / konfigurasi |
|---|---|
| MCU | ESP32-S3-WROOM-1 N16R8 |
| Flash | 16 MB |
| PSRAM | 8 MB Octal PSRAM |
| Display | OLED SH1106, 128×64, I²C |
| Sub-GHz | Modul CC1101, SPI |
| NFC | Modul PN532, I²C |
| Penyimpanan | Slot microSD, SPI khusus |
| Infrared | Jalur IR TX dan IR RX |
| Input | 6 tombol tactile: Up, Down, Left, Right, OK, Back |
| Ekspansi | Header UART eksternal |
| NRF24 | Opsional; tidak terpasang pada konfigurasi perangkat saat ini |

## Komponen hardware

Komponen/modul yang digunakan atau didukung oleh profil ZeroX32 Modular:

1. **ESP32-S3-WROOM-1 N16R8** — pengendali utama, dengan flash 16 MB dan PSRAM 8 MB.
2. **OLED SH1106 128×64** — antarmuka tampilan melalui I²C0.
3. **CC1101** — transceiver Sub-GHz melalui SPI2, dengan dua jalur kontrol GDO.
4. **PN532** — pembaca/penulis NFC melalui I²C0. PN532 berbagi jalur SDA/SCL dengan OLED, tetapi memakai alamat I²C berbeda.
5. **Slot microSD** — penyimpanan file aplikasi dan data melalui SPI3 khusus.
6. **Rangkaian Infrared TX/RX** — jalur GPIO terpisah untuk pemancar dan penerima IR.
7. **Enam tombol tactile** — input navigasi aktif LOW dengan pull-up.
8. **Header UART eksternal** — RX/TX untuk perangkat tambahan.
9. **NRF24L01 (opsional)** — profil menyediakan jalur CS dan CE serta berbagi bus SPI2. Modul ini tidak diperlukan untuk fungsi CC1101 maupun PN532.

> Daftar ini menjelaskan komponen/modul pada profil firmware. Skema rangkaian power supply, nilai resistor, regulator, rangkaian driver IR, dan detail layout PCB tidak didefinisikan oleh file konfigurasi firmware sehingga tidak diasumsikan di sini.

## Mapping pinout ZeroX32 Modular

### Bus SPI2 — CC1101 dan NRF24 opsional

| Sinyal | GPIO | Koneksi |
|---|---:|---|
| SCK | 14 | CC1101, NRF24 opsional |
| MOSI | 13 | CC1101, NRF24 opsional |
| MISO | 12 | CC1101, NRF24 opsional |
| CC1101 CS | 10 | Chip Select CC1101 |
| CC1101 GDO0 | 11 | Data/interrupt CC1101 |
| CC1101 GDO2 | 9 | Data/interrupt CC1101 |
| NRF24 CS | 46 | Chip Select NRF24 opsional |
| NRF24 CE | 3 | Chip Enable NRF24 opsional |

CC1101 dan NRF24 menggunakan jalur clock/data yang sama, tetapi masing-masing memiliki jalur CS sendiri. Pastikan hanya perangkat yang sedang diakses yang mengaktifkan CS.

### Bus I²C0 — OLED dan PN532

| Sinyal | GPIO | Koneksi |
|---|---:|---|
| SDA | 18 | SH1106 dan PN532 |
| SCL | 17 | SH1106 dan PN532 |
| Alamat SH1106 | 0x3C | Display |
| Alamat PN532 | 0x24 | NFC, alamat 7-bit |

**PN532 menggunakan I²C, bukan SPI.** Hubungkan SDA PN532 ke GPIO18 dan SCL PN532 ke GPIO17. Jalur ini sama dengan OLED SH1106. Karena alamat perangkat berbeda, keduanya dapat berbagi satu bus I²C.

Atur selector/interface switch pada modul PN532 ke posisi **I²C**. Jangan menghubungkan CS/SSEL PN532 ke GPIO8 untuk konfigurasi ini. Profil ini menggunakan polling status I²C; pin IRQ dan RST PN532 tidak ditetapkan pada mapping ZeroX32 ini.

### Bus SPI3 — microSD khusus

| Sinyal | GPIO |
|---|---:|
| CS | 5 |
| SCK | 15 |
| MOSI | 16 |
| MISO | 7 |

microSD memakai bus SPI terpisah dari CC1101. Jangan menukar pin SPI3 dengan jalur SPI2.

### Infrared

| Fungsi | GPIO |
|---|---:|
| IR TX | 41 |
| IR RX | 42 |

### Tombol navigasi

Semua tombol menggunakan logika **aktif LOW** (tombol menghubungkan GPIO ke GND saat ditekan).

| Tombol | GPIO |
|---|---:|
| Up | 38 |
| Down | 6 |
| Left | 45 |
| Right | 0 |
| OK | 47 |
| Back | 48 |

### UART eksternal

| Fungsi | GPIO |
|---|---:|
| RX ESP32 | 40 |
| TX ESP32 | 39 |

Perhatikan arah koneksi UART: RX perangkat dihubungkan ke TX lawan, dan TX perangkat ke RX lawan. Gunakan level logika 3,3 V.

## Konfigurasi firmware

File **Pinout.txt** adalah sumber utama mapping GPIO. File **components/furi_hal/boards/board_DIY.h** merupakan hasil generate dan tidak boleh diedit sebagai sumber konfigurasi utama.

Jalankan generator board:

```bash
python tools/gen_diy_board.py
```

Konfigurasi ZeroX32 mengaktifkan:
- SH1106 melalui I²C0.
- PN532 melalui I²C0 bersama SH1106.
- CC1101 melalui SPI2.
- microSD melalui SPI3.
- Infrared TX/RX.
- Enam tombol navigasi.

NRF24 tetap opsional. Jika modul NRF24 tidak dipasang, fungsi NRF24 tidak perlu digunakan dan pin CS/CE-nya tidak perlu dihubungkan ke modul lain.

## Build

Persyaratan toolchain:
- ESP-IDF **v5.4.1**.
- Python 3.
- ESP-IDF environment sudah diaktifkan.

Build firmware ZeroX32:

```bash
./build_diy.sh
```

Pada Windows, jalankan perintah dari terminal PowerShell yang sudah mengaktifkan environment ESP-IDF sesuai instalasi lokal.

## Pemeriksaan awal hardware

1. Pastikan selector PN532 berada pada mode **I²C**.
2. Pastikan SDA/SCL OLED dan PN532 terhubung ke GPIO18/GPIO17.
3. Pastikan modul PN532 mendapat catu daya dan GND bersama ESP32.
4. Pastikan CC1101 menggunakan SPI2: SCK14, MOSI13, MISO12, CS10.
5. Pastikan microSD menggunakan SPI3: SCK15, MOSI16, MISO7, CS5.
6. Periksa kembali tombol aktif LOW dan jalur IR TX/RX.

Jika log menampilkan **PN532 not found**, periksa mode interface modul, sambungan SDA/SCL, catu daya, ground, dan alamat I²C. Keberhasilan inisialisasi I²C saja belum membuktikan bahwa PN532 merespons perintah firmware.

## Referensi implementasi

Backend PN532 menggunakan implementasi I²C dari [repo asli Sor3nt](https://github.com/Sor3nt/Flipper-Zero-ESP32-Port), dengan pemetaan pin ZeroX32 Modular pada **Pinout.txt**. Penyesuaian board ini menggunakan bus I²C yang sama untuk OLED SH1106 dan PN532.
