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

Bit-banged on plain GPIO, following the Renesas ForgeFPGA Configuration Guide (section 7.1, Figure 26). MISO is the FPGA's CONFIG signal (FPGA GPIO6).

1. SS, SCK, MOSI low; MISO is a plain input **without pull-up**
2. PWR low, 20 ms, EN low as well, both low for 300 ms, then EN and PWR high
3. wait for CONFIG (MISO) to go **low** (within 5 ms); if it does not, the load fails
4. wait 3 ms, SS high for 3 us, SS low
5. stream the bitstream, MSB first, SPI mode 0, roughly 300 kHz
6. clock zeros until CONFIG goes **high** (up to 10 ms, normally no extra clock is needed); if it does not, the load fails
7. SS high, then SS/SCK/MOSI/MISO released as inputs (the FPGA design owns them from here); LED blinks slowly (fast blink = load failed)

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

## Loading again without a power cycle

The loader resets the FPGA itself and uses the documented CONFIG handshake, so a design can be loaded repeatedly without replugging the board; the new design runs after every load. The earlier SPI-peripheral sequence (SS pulse of 2 ms, no look at CONFIG, two EN/PWR cycles) configured the fabric but left a second design not running; the handshake above fixed it. Do not enable a pull-up on the MISO pad while loading. Without the reset (PWR/EN low) and the wait for CONFIG low, a warm load is not reliable.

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
- Warm reload: the CONFIG handshake was verified on a Shrike Lite in one run without unplugging or rebooting the RP2040: a slow blink was replaced by a fast blink, and CONFIG went low after the reset and high after the stream on every load. This loader build was board-tested the same way: the RAM flavour loaded a slow blink, then, without unplugging, a fast blink over the running design; the FPGA LED changed from slow to fast and the loader reported success both times.

## Licence

GPL-2.0, like the rest of the repository.
