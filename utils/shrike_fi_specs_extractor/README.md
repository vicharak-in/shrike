# Shrike-Fi ESP32-S3 Hardware Information Extractor

A small Arduino sketch that prints a runtime inventory of the **Shrike-Fi
board's ESP32-S3 hardware**. The sketch is intended as a practical board-verification and exploration utility. It gives developers a quick way to inspect the configuration exposed by the Arduino-ESP32 framework without needing separate
command-line tools.

## Why this sketch?

This sketch makes that information easy to verify and also reports several other useful details, including:

- ESP32-S3 chip model, revision, core count, and CPU frequency
- Reported flash capacity, clock speed, and read mode
- PSRAM presence and available PSRAM
- Heap usage and largest allocatable heap block
- Current sketch size and available OTA application space
- Arduino-ESP32 core and ESP-IDF versions
- Factory Wi-Fi station, Wi-Fi access-point, and Bluetooth MAC
  addresses
- Flash partitions, their offsets, sizes, and end addresses
- Total space assigned to the listed partitions and the remaining
  address space

## Requirements

- Shrike-Fi board
- Arduino IDE **2.3.11** (the version used during testing)
- ESP32 board support package / Arduino-ESP32 core
- USB data cable
- Serial monitor

The sketch was tested with Arduino-ESP32 core **4.0.0** and ESP-IDF **v6.1.1**. Output and available APIs may vary with other core versions.

## How to use

1. Connect the Shrike-Fi board to your computer using a USB data cable.
2. Open `ShrikeFi_Specs_Extractor.ino` in Arduino IDE.
3. Select **Tools → Board → esp32 → ESP32S3 Dev Module** (or the equivalent entry in your installed ESP32 board package).
4. Select the serial port corresponding to the board.
5. Under **Tools**, configure:
   - **Flash Size:** `8MB`
   - **Partition Scheme:** `8M with spiffs`
6. Compile and upload the sketch.
7. Open **Tools → Serial Monitor**.
8. Set the baud rate to **115200**.
9. Read the inventory printed after the board starts.

## Example output

The following is a representative output from the tested Shrike-Fi board. MAC addresses are redacted here because they are device-specific identifiers.

```text
--- ESP32-S3 device inventory ---
Chip model:             ESP32-S3
Chip revision:          2
CPU cores:              2
CPU frequency:          240 MHz
Flash detected:         8388608 bytes (8.00 MiB)
Flash speed:            80 MHz
Flash read mode:        QIO
PSRAM detected:         no
Heap total:             404496 bytes
Heap free now:           364144 bytes
Heap minimum since boot: 359008 bytes
Largest free heap block: 303092 bytes
Running sketch size:    286928 bytes
Next OTA app partition: 3342336 bytes
Arduino-ESP32 core:     4.0.0
ESP-IDF version:        v6.1.1-dirty

--- Factory MAC addresses ---
Wi-Fi station MAC      XX:XX:XX:XX:XX:XX
Wi-Fi access-point MAC XX:XX:XX:XX:XX:XX
Bluetooth MAC          XX:XX:XX:XX:XX:XX

--- ESP32-S3 radio capabilities ---
Wi-Fi:                  2.4 GHz, 802.11 b/g/n
Bluetooth:              Bluetooth LE; no Bluetooth Classic

--- Flash partition table ---
nvs              type=0x01 subtype=0x02 start=0x009000 size=   20480 bytes (  20.00 KiB) end=0x00E000
otadata          type=0x01 subtype=0x00 start=0x00E000 size=    8192 bytes (   8.00 KiB) end=0x010000
app0             type=0x00 subtype=0x10 start=0x010000 size= 3342336 bytes (3264.00 KiB) end=0x340000
app1             type=0x00 subtype=0x11 start=0x340000 size= 3342336 bytes (3264.00 KiB) end=0x670000
spiffs           type=0x01 subtype=0x82 start=0x670000 size= 1572864 bytes (1536.00 KiB) end=0x7F0000
coredump         type=0x01 subtype=0x03 start=0x7F0000 size=   65536 bytes (  64.00 KiB) end=0x800000
Assigned partition sizes: 8351744 bytes (7.96 MiB)
Not assigned to listed partitions: 36864 bytes (0.04 MiB)
```

Values such as heap availability, sketch size, and partition layout can differ depending on the selected board settings, core version, and compiled sketch.

## Understanding the output

### Flash capacity versus partition allocation

On the tested board, the sketch reported:

- **Detected flash capacity:** 8,388,608 bytes (8 MiB)
- **Partition space assigned:** 8,351,744 bytes (approximately 7.96 MiB)
- **Address space not covered by the listed partitions:** 36,864 bytes (approximately 0.04 MiB)

The partition table describes how the configured flash address space is divided between application slots, NVS, SPIFFS, OTA metadata, and the coredump partition.

The `Not assigned to listed partitions` figure is calculated by subtracting the sizes of the partitions returned by the partition-table API from the flash size reported by the framework. It should **not** be interpreted as a recommendation to write directly to that region. The sketch does not inspect every possible flash use or establish that an unassigned region is safe for application data.

### OTA application space

With the `8M with spiffs` partition scheme, the example reports application slots (**app0, app1**) size of 3,342,336 bytes. `ESP.getFreeSketchSpace()` reports the available space in the next OTA application partition; it is not the total physical flash capacity.

## What this sketch does not do

- It does not benchmark flash read/write performance.
- It does not perform a destructive flash test.
- It does not verify flash integrity or guarantee the physical flash
  part's full usable capacity.
- It does not test Wi-Fi connectivity, Bluetooth communication,
  antenna performance, or radio range.
- It does not determine whether unassigned flash address space is safe
  to use.
- It does not change the board's flash size or partition table; those
  are configured through the Arduino build settings.

## Privacy note

The sketch prints factory MAC addresses. These are unique device identifiers. Avoid posting unredacted serial output publicly, especially when sharing logs from a personally owned or deployed board.

## Technical notes

The sketch uses Arduino-ESP32 APIs and ESP-IDF interfaces:

- `ESP` methods for chip, flash, heap, sketch, and framework
  information
- `psramFound()` and PSRAM APIs for external RAM detection
- `esp_read_mac()` for factory MAC address retrieval
- `esp_partition_find()` and related partition APIs to enumerate the
  partition table

The Wi-Fi and Bluetooth capability lines are descriptive information for the ESP32-S3 platform; they are printed as fixed text rather than discovered dynamically by probing the radio.

## Contribution notes

This is a lightweight community utility intended to help Shrike-Fi
owners inspect their boards and share consistent diagnostic information.

The initial implementation was developed with AI assistance and then verified and exercised on a Shrike-Fi board. Please review, test, and adapt it as needed before relying on it for hardware validation.

Feedback, corrections, and improvements are welcome.
