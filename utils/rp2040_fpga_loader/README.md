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
3. steps 1 and 2 once more (two power cycles in total, see Warm reload below)
4. SS high 2 ms, then low
5. stream the SPI `.bin` on `spi0`, 1 MHz, mode 0, MSB first
6. SS high, 100 ms
7. SCK/MOSI/MISO/SS released as inputs (the FPGA design owns them from here); LED blinks slowly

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

## Warm reload

A single power cycle is only reliable on the first load after a USB power-up. A later load (second load without replugging) could configure the fabric but leave plain FPGA GPIO outputs frozen. The loader therefore power-cycles the FPGA twice before configuring, and releases SS together with SCK/MOSI/MISO afterwards; this is the sequence used by the shrike-usb-dfu firmware for the same board. Why the second cycle is needed is not understood.

Update (later test with the shrike-usb-dfu firmware, which uses the same two-cycle sequence): on a Shrike Lite, loading a blinky into the FPGA twice without replugging left the FPGA LED steady on the second load, and only removing USB power recovered it. The same was seen on a Shrike-Fi. So, in practice, expect one reliable FPGA load per power-up: if a reloaded design does not run, unplug and replug the board. EN/PWR appear to act as sleep/reset controls rather than switching the FPGA supply, so the loader cannot do a real power cycle itself.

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
- TinyUSB: the SDK's `lib/tinyusb` submodule must be initialised (or `-DPICO_TINYUSB_PATH=...` given). Without it CMake only warns and the loader builds without USB: it still configures the FPGA, but the board then does not enumerate on USB.
- Warm reload: Measured on a Shrike Lite (a design was already loaded, so every load was a warm reload; design toggling FPGA GPIO17, read back on RP2040 GPIO15 for 3 x 4 s per load): 3/3 loads with the old single-cycle sequence and 3/3 loads with the two-cycle sequence showed the output toggling (6 transitions in 4 s each). The frozen-output case seen earlier was therefore not reproduced in this test, and these runs do not show a difference between the two sequences. Two power cycles stays because it is what the shrike-usb-dfu firmware needed for reliable loading, but treat the warm-reload behaviour of this loader as not fully characterised (see Warm reload above: one reliable load per power-up).

## Licence

GPL-2.0, like the rest of the repository.
