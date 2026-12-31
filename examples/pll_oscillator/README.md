# pll_oscillator

**Difficulty:** Intermediate

**Uses MCU:** No

**External Hardware:** Two jumper wires, Logic Analyzer (optional)

## Overview

This project implements the Renesas application note **"How to Drive PLL from Oscillator"** using the same SLG47910 FPGA found on Shrike-Lite. The design demonstrates selecting the PLL input clock source, using bypass mode, and adjusting PLL frequency parameters dynamically. 

It also includes a simple 4-bit counter driven by the PLL clock output, allowing real-time frequency observation on output pins.

## Compatibility

| Board                | Renesas                                | Open source                            |
| -------------------- | -------------------------------------- | -------------------------------------- |
| Shrike-Lite (RP2040) | ✅ Tested                               | ✅ Tested, with `SEL` and `BYP` set in the design |
| Shrike (RP2350)      | ✅ Tested                               | ⬜ Untested                             |
| Shrike-fi (ESP32-S3) | ❌ Do not load: GPIO2 is the oscillator | ❌ Do not load: GPIO2 is the oscillator |

> FPGA bitstream is the same across all boards.

## Hardware Setup

`SEL` and `BYP` are only on the FPGA header, so set them with jumper wires:

* FPGA GPIO0 (`SEL`) to GND: use the internal 50 MHz oscillator
* FPGA GPIO1 (`BYP`) to GND: use the PLL output

Optional:

* Logic analyzer to observe counter outputs

> **Warning:** do not connect a clock or any other signal source to FPGA GPIO2. This project drives `COUNTER[1]` on that
> pin, and two outputs driving each other can damage the FPGA. Because of this, the external clock (`SEL = 1`) cannot be
> used without changing the pin mapping first.

## Quick Start (Pre-Built Bitstream)

1. Load the FPGA bitstream using ForgeFPGA toolchain
2. Observe counter outputs on FPGA pins
3. Toggle control signals:

   * `SEL` → keep it at 0 (internal oscillator)
   * `BYP` → enable/disable PLL
4. Expected result: Counter frequency changes based on PLL configuration

## Build From Source

### FPGA with the open-source tools

Set up the [open-source flow](../../utils/open_flow/README.md), then run this in the example's folder:

```
make -C open_source
```

The bitstream is `open_source/build/pll_oscillator_open.bin`.

### FPGA with Renesas Go Configure

1. Open project in Go Configure Software Hub
2. Configure PLL parameters and I/O mapping
3. Generate bitstream

### Firmware

No firmware required for this example.

## How It Works

The design demonstrates PLL configuration and clock routing inside the FPGA.

### Function Summary

| Feature                                                   | Status |
| --------------------------------------------------------- | ------ |
| PLL driven from internal 50MHz oscillator                 | ✔      |
| PLL driven from external clock (GPIO2)                    | ✘ GPIO2 is used by `COUNTER[1]` |
| Bypass mode support                                       | ✔      |
| Live frequency scaling via REFDIV/FBDIV/POSTDIV1/POSTDIV2 | ✔      |
| 4-bit counter running off PLL output                      | ✔      |

Operation matches the Renesas reference implementation.

### Clock Source Selection

| SEL | PLL Reference Source         |
| --- | ---------------------------- |
| 0   | Internal 50 MHz OSC          |
| 1   | External clock through GPIO2. Not usable here, see the [warning](#hardware-setup) |

### Signal Description

| Signal          | Purpose                          |
| --------------- | -------------------------------- |
| SEL (GPIO0)     | Clock select — internal/external |
| BYP (GPIO1)     | Bypass PLL direct-through clock  |
| PLL_CLK         | PLL output used as system clock  |
| COUNTER[0] (GPIO7)  | PLL_CLK / 2                  |
| COUNTER[1] (GPIO2)  | PLL_CLK / 4                  |
| COUNTER[2] (GPIO18) | PLL_CLK / 8                  |
| COUNTER[3] (GPIO17) | PLL_CLK / 16                 |

* When `BYP = 1` → PLL output = reference clock
* When `BYP = 0` → PLL output is scaled using divider/multiplier

---

## PLL Frequency Equation

From Renesas documentation:

```text
FOUT = FREFF × (FBDIV / (REFDIV × POSTDIV1 × POSTDIV2))
```

Where:

* `FREFF` = Internal 50 MHz oscillator

This project uses REFDIV = 2, FBDIV = 28, POSTDIV1 = 7 and POSTDIV2 = 5, so FOUT = 20 MHz.



### Example Configurations

| FREF (MHz) | REFDIV | FBDIV | POST1 | POST2 | FOUT (MHz) |
| ---------- | ------ | ----- | ----- | ----- | ---------- |
| 50         | 2      | 32    | 5     | 4     | 40         |
| 50         | 3      | 40    | 7     | 7     | 13.6       |
| 50         | 1      | 16    | 4     | 2     | 100        |

---

## Testing this on Shrike-Lite

1. Load bitstream using ForgeFPGA toolchain
2. Connect logic analyzer to counter pins
3. Keep `SEL` at 0, for the internal oscillator
4. Toggle `BYP` to enable/disable PLL processing
5. Observe frequency change in real time

Reference document:
https://www.renesas.com/en/document/apn/fg-006-how-drive-pll-oscillator?r=25546631

---

## Expected Output

* Counter output frequency changes based on PLL configuration
* `BYP = 0`: 20 MHz from the PLL, so `COUNTER[3]` is 1.25 MHz
* `BYP = 1`: the 50 MHz reference directly, so `COUNTER[3]` is about 3.1 MHz

The behavior should match the Renesas application note exactly.
