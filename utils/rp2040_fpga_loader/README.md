# rp2040_fpga_loader

A small bare-metal Pico SDK program that configures the FPGA (SLG47910) on a **Shrike Lite** from the RP2040, with no MicroPython, no Arduino and no filesystem. It comes in two flavours built from the same `main.c`:

| Flavour | Bitstream lives in | Output | Flash on the RP2040 |
| ------- | ------------------ | ------ | ------------------- |
| **RAM** (`shrike_fpga_loader_ram`) | a slot in the loader image, patched by `shrike_lite_load.py`; image runs from SRAM | `.bin` | untouched |
| **Flash** (`shrike_fpga_loader_flash`) | compiled into the firmware (`.incbin`) | `.uf2` | written (normal drag-and-drop) |

The RAM flavour is handy for trying bitstreams: nothing is erased, and a reset brings back whatever firmware is on flash. The flash flavour gives one `.uf2` that holds both the firmware and the bitstream and configures the FPGA on every boot.

## Pins and sequence

| Signal | RP2040 GPIO |
| ------ | ----------- |
| FPGA EN | 13 |
| FPGA PWR | 12 |
| SS | 1 |
| SCK | 2 |
| MOSI | 3 |
| MISO | 0 |
| LED | 4 |

1. SS, EN, PWR low, 100 ms
2. EN, PWR high, 100 ms
3. SS high 2 ms, then low
4. stream the SPI `.bin` on `spi0`, 1 MHz, mode 0, MSB first
5. SS high, 100 ms
6. SCK/MOSI/MISO released as inputs (the FPGA design owns them from here); LED blinks slowly

## Build

Needs the Pico SDK (`PICO_SDK_PATH`), CMake and `arm-none-eabi-gcc`.

RAM flavour:

```
cd utils/rp2040_fpga_loader
cmake -B build -DPICO_SDK_PATH=/path/to/pico-sdk
cmake --build build
# -> build/shrike_fpga_loader_ram.bin
```

Flash flavour (bitstream embedded):

```
cmake -B build_flash -DPICO_SDK_PATH=/path/to/pico-sdk -DBITSTREAM=/path/to/design.bin
cmake --build build_flash
# -> build_flash/shrike_fpga_loader_flash.uf2   (drag onto the RPI-RP2 drive in BOOTSEL mode)
```

`design.bin` is the SPI bitstream (46,408 bytes) produced by the Go Configure Software Hub flow or the open flow (Yosys + nextpnr-himbaechel, forgefpga-flow), e.g. `examples/led_blink/bitstream/led_blink.bin`.

## Use (RAM flavour)

```
python3 shrike_lite_load.py design.bin
```

This patches the bitstream into the loader image and runs

```
picotool reboot -u -f
picotool load -x -t bin <patched image> -o 0x20000000
```

`picotool reboot -u -f` needs the running firmware to have the Pico reset interface (the stock Shrike firmware does not guarantee that). If it fails, hold BOOT while plugging in USB and run the script with `--no-reboot-to-bootsel`. Options: `--loader PATH`, `--picotool PATH`, `--reboot-secs N` (the loader reboots the RP2040 into the firmware on flash after N seconds; default 0 = stay in the loader). The loader prints `shrike loader: configured FPGA with N bytes` on its USB-CDC port.

A loader image without a patched bitstream blinks the LED fast and does not touch the FPGA.

## Tested

- Shrike Lite: bitstreams built with the open forgefpga-flow (blinkies; a design toggling FPGA GPIO17/18, seen on RP2040 GPIO15/14) configure and run with the RAM flavour, including `--reboot-secs` (back to the firmware on flash afterwards).
- Shrike Lite: the flash `.uf2` (blinky embedded) boots straight into the loader from flash (USB CDC enumerates).
- Both flavours build with Pico SDK 2.x (TinyUSB submodule initialised) / `arm-none-eabi-gcc`.

## Limitations

- Shrike Lite (RP2040) only. Shrike (RP2350) and Shrike-Fi (ESP32-S3) use different pins/chips.
- Bitstream slot is 64 KiB (`BS_MAX`).
- The FPGA is configured volatilely: it has to be loaded again after power loss.
- No readback/verification of the configuration.

## Licence

GPL-2.0, like the rest of the repository.
