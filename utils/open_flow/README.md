# Open-source flow for the examples

Most examples build with open-source tools as well as with Renesas Go Configure Software Hub. The Verilog in
`ffpga/src/` is shared by both flows.

This flow is the work of [Project Inkwell](https://github.com/Project-Inkwell). Their
[open-shrike](https://github.com/Project-Inkwell/open-shrike) project provides the build flow, the SLG47910 device database and the
nextpnr support for the chip. **Thank you to its authors and contributors** for making an open toolchain for Shrike
possible. The flow also builds on [Yosys](https://github.com/YosysHQ/yosys) and
[nextpnr](https://github.com/YosysHQ/nextpnr).

## Set up

Clone open-shrike next to this repository, and follow the
[tools setup guide](../../docs/tools_setup_guide.md) to choose a container or tools on your computer:

```
git clone --recurse-submodules https://github.com/Project-Inkwell/open-shrike
```

If it is somewhere else, add `OPEN_SHRIKE=/path/to/open-shrike` to the `make` commands.

## Build an example

```
make -C examples/led_blink/open_source
```

The bitstream is `examples/led_blink/open_source/build/led_blink_open.bin`. Load it the same way as a pre-built one.
The `.bin` files in `bitstream/` come from Go Configure.

## What is in `open_source/`

| File | Purpose |
|---|---|
| `Makefile` | Lists the Verilog sources |
| `<name>_open.pcf` | Pins and pull-ups |
| `<name>_open.v` | Wrapper that joins each pin's in, out and output-enable ports into one pad |

`convert.py` generated these from the example's `.ffpga` project. For a new example, or after changing pins or sources in
Go Configure, run it again (it needs Yosys on the PATH):

```
utils/open_flow/convert.py my_example
```

Go Configure's internal reset signal is not available in this flow. For designs that use it, the wrapper makes a short
power-on reset instead.

## Test on a board

`utils/open_flow/board_test.py` checks the examples that need no wiring. It needs `mpremote` and the Shrike MicroPython
firmware on the board. Add `--shipped` to run the same tests on the bitstreams in `bitstream/`. With more than one board
plugged in, choose one with `--port /dev/ttyACM0`.

The bitstreams are the same for every board, and the script detects which one is connected:

| Board | Tests | Tested |
|---|---|---|
| Shrike-lite (RP2040) | All 13 | Yes |
| Shrike (RP2350) | All 13, same pins as Shrike-lite | Not yet |
| Shrike-fi (ESP32-S3) | 9 | Yes |

On Shrike-fi, 8 of the 9 tests pass, and `vector8_cpu` has the problem listed below. `led_blink`, `breathing_led`,
`morse_blink` and `uart_led` were checked by eye. The script copies each bitstream to the board as `design.bin`, and
translates pin numbers, because most of the examples' own scripts use the RP2040's. Use the board's USB port that goes
through the serial chip. Do not interrupt a load: the FPGA may then need the board to be plugged in again.

On Shrike-fi, FPGA GPIO17 and 18 go to the header and not to the ESP32-S3, so the three protocol bridges are skipped. So is
`gpio_extender_14pin`: it drives FPGA GPIO2, which is connected to the 50 MHz oscillator's output on that board. Do not
load that example on a Shrike-fi, or `pll_oscillator`, which drives the same pin. `quadrature_decoder` uses GPIO2 as an
input, so it needs another pin there. This applies to the pre-built bitstreams too.

## Status

Built with Yosys 0.71. The speeds are the highest clock in MHz, for a slow chip at 85 °C and a typical chip at 25 °C. The
board clock is 50 MHz. A design below that on the first number may not work on every board.

| Example | Builds | Slow / typical | On Shrike-lite | On Shrike-fi |
|---|---|---|---|---|
| `breathing_led` | Yes | 65.2 / 119.3 | Pass | Pass |
| `button_debouncer` | Yes | 45.4 / 86.0 | [Bounty](../../bounty.md) | [Bounty](../../bounty.md) |
| `cordic` | Yes | 40.7 / 75.9 | Pass | Pass |
| `counter_4bit` | Yes | 52.1 / 98.0 | Pass | Pass |
| `dspi_pio_echo` | Yes | 51.9 / 95.9 | Not tested | Not tested |
| `evm` | No: the design needs 869 LUT cells and the chip has 560 | - | - | - |
| `gpio_extender_14pin` | Yes | 71.3 / 129.7 | GPIO2 misreads, with the shipped bitstream too | Do not load |
| `gpio_extender_8pin` | Yes | 82.6 / 149.7 | Pass | Pass |
| `i2c_led` | Yes | 51.1 / 95.8 | Pass | Pass |
| `led_blink` | Yes | 56.9 / 105.5 | Pass | Pass |
| `led_reaction_timer` | No: the `%` operator needs a longer carry chain than the flow supports | - | - | - |
| `logic_gates/and` | Yes | no clock | Not tested | Not tested |
| `logic_gates/nand` | No: the project file has the LED output and output-enable pins swapped | - | - | - |
| `logic_gates/nor` | Yes | no clock | Not tested | Not tested |
| `logic_gates/not` | Yes | no clock | Not tested | Not tested |
| `logic_gates/or` | Yes | no clock | Not tested | Not tested |
| `logic_gates/xor` | Yes | no clock | Not tested | Not tested |
| `morse_blink` | Yes | 26.8 / 50.8 | Pass | Pass |
| `pll_oscillator` | Yes | 128.5 / 228.2 | Not tested | Do not load |
| `pmod_dual_7seg` | Yes | 52.5 / 96.1 | [Bounty](../../bounty.md) | [Bounty](../../bounty.md) |
| `pmod_led_blink` | Yes | 57.7 / 105.0 | [Bounty](../../bounty.md) | [Bounty](../../bounty.md) |
| `pmod_led_patterns` | Yes | 21.3 / 40.2 | [Bounty](../../bounty.md) | [Bounty](../../bounty.md) |
| `protocol_translator/i2c_to_spi_bridge` | No: Yosys stops because `SPI_CLK_DIV` is not declared in the source | - | - | - |
| `protocol_translator/i2c_to_uart_bridge` | Yes | 36.9 / 40.3 | Pass | [Bounty](../../bounty.md) |
| `protocol_translator/spi_to_i2c_bridge` | Yes | 55.3 / 100.3 | Pass | [Bounty](../../bounty.md) |
| `protocol_translator/spi_to_uart_bridge` | No: flip-flop placement fails with Yosys 0.71 | - | - | - |
| `protocol_translator/uart_to_i2c_bridge` | Yes | 54.0 / 97.7 | Pass | [Bounty](../../bounty.md) |
| `protocol_translator/uart_to_spi_bridge` | No: flip-flop placement fails | - | - | - |
| `pwm_4ch` | Yes | 40.9 / 75.3 | [Bounty](../../bounty.md) | [Bounty](../../bounty.md) |
| `quadrature_decoder` | Yes | 48.5 / 89.4 | [Bounty](../../bounty.md) | Needs another pin |
| `shrike_picorv32` | No: the design needs 684 LUT cells and the chip has 560 | - | - | - |
| `shrike_picorv32_xip` | No: the design needs 660 LUT cells and the chip has 560 | - | - | - |
| `shrike_serv` | No: the design runs out of block RAM | - | - | - |
| `spi_loopback_led` | Yes | 78.1 / 142.6 | Pass | Pass |
| `spi_to_usb` | No: Yosys stops on a parameter name mismatch in the source | - | - | - |
| `stack_processor` | Yes | 38.9 / 41.3 | Pass | Pass |
| `uart_led` | Yes | 40.6 / 76.6 | Pass | Pass |
| `uart_sum` | Yes | 49.3 / 90.3 | Pass | Pass |
| `ultrasonic_sensor` | No: Yosys stops on a non-integer constant in the source | - | - | - |
| `usb_to_spi` | Yes | 49.4 / 90.3 | [Bounty](../../bounty.md) | [Bounty](../../bounty.md) |
| `vector4_cpu` | Yes | 22.4 / 42.3 | Pass | Pass |
| `vector8_cpu` | Yes | 47.5 / 88.1 | Sometimes loses an instruction (unsynchronised `spi_ss_n`) | Sometimes loses an instruction |
| `ws2812_led` | Yes | 49.4 / 91.2 | [Bounty](../../bounty.md) | [Bounty](../../bounty.md) |
