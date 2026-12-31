(hardware_overview)=

# Shrike - Hardware Overview

Shrike is a family of low-cost, low-power development boards that pair a Renesas FPGA with a microcontroller. Hobbyists, students, and professionals can use the boards to prototype FPGA designs.



::::{tab-set}
:::{tab-item} Shrike/Shrike-lite

## Hardware Features

- Renesas FPGA with 1120 5-input LUTs
- MCU - RP2350/RP2040  
- PMOD Connector  
- Reset Button  
- Boot Select Button  
- USB Type-C for Power & Programming
- MCU User LED  
- FPGA User LED  
- 23 MCU GPIO  
- 14 FPGA GPIOs
- 6 Bit FPGA MCU Link  
- Breadboard compatible


## GPIOs

Shrike and Shrike-lite expose 23 MCU I/O pins and 14 FPGA I/O pins. All use 3.3 V logic.

The headers provide 3.3 V and 5 V power rails for external peripherals.


## PMOD Connector

The PMOD connector supports peripherals that use 3.3 V logic.

> **Note:** Applying more than 3.3 V to an I/O pin can permanently damage the board.


## Type C Port

Connect the board to a host computer with a USB Type-C cable for programming and power.


## User LEDs

The board has one user LED for the MCU and one for the FPGA.
The RP2350/RP2040 LED is connected to GPIO 04 and the FPGA LED is connected to GPIO 16.

Both LEDs are active high. A high GPIO output turns the LED on, and a low output turns it off.


## FLASH

The RP2350/RP2040 uses a W25Q32JV QSPI flash chip (32 Mbit / 4 MB) to store firmware and the FPGA bitstream.


## Programming

Program the RP2040/RP2350 with MicroPython, Arduino, or the Raspberry Pi Pico C SDK. Use Verilog for the FPGA, with the [open-source tools or Renesas Go Configure Software Hub](./tools_setup_guide.md).


## Powering the Board

The board can be powered using one of these two methods:

1. The USB Type-C port
2. Header 1 marked 5V and any of the GND pins on the board  

> **Note:** The board can be powered using the USB Type-C port or the header marked 5V. Do not power the board using both methods at the same time as this will damage the board.

Supply only 5 V through USB Type-C or the power header. The board has a voltage regulator that converts 5 V to 3.3 V for the RP2350/RP2040 and the FPGA.

The voltage on the PMOD connector is 3.3V.



:::


:::{tab-item} Shrike-fi



## Hardware Features

- Renesas FPGA with 1120 5-input LUTs
- MCU - ESP32-S3
- PMOD Connector  
- Reset Button  
- Boot Select Button  
- USB Type-C for Power & Programming
- MCU User LED  
- FPGA User LED  
- 24 MCU GPIO  
- 14 FPGA GPIOs
- 4 Bit FPGA MCU Link  
- Breadboard compatible


## GPIOs

Shrike-fi exposes 24 MCU I/O pins and 14 FPGA I/O pins. All use 3.3 V logic.

The headers provide 3.3 V and 5 V power rails for external peripherals.


## PMOD Connector

The PMOD connector supports peripherals that use 3.3 V logic.

> **Note:** Applying more than 3.3 V to an I/O pin can permanently damage the board.


## Type C Port

Shrike-fi has two USB Type-C connectors for programming and power.


## User LEDs

The board has one user LED for the MCU and one for the FPGA.
The ESP32-S3 LED is connected to GPIO 21 and the FPGA LED is connected to GPIO 16.

Both LEDs are active high. A high GPIO output turns the LED on, and a low output turns it off.


## WiFi and BLE

The Shrike-fi dev board with ESP32-S3 supports 2.4 GHz, 802.11 b/g/n Wi-Fi 4 and Bluetooth 5 (LE).
These are on-chip features of ESP32-S3.

## FLASH

The ESP32-S3 uses a W25Q32JV QSPI flash chip (32 Mbit / 4 MB) to store firmware and the FPGA bitstream.

Shrike-fi also supports optional 8 MB PSRAM.


##  Optional Add-On

Shrike-fi supports two optional hardware add-ons.

### 1. PSRAM

Shrike-fi can be equipped with an optional 8 MB PSRAM. Depending on the variant purchased, the PSRAM may come pre-soldered or left unpopulated. If you choose to buy without it soldered, you can add it later. The part number is **LY68L6400SLIT**, and the designator is **U10**.


### 2. Battery Management System  

The base board leaves the battery management and charging components unpopulated (DNP).


The complete BOM for the BMS and charging circuit is available in the table below. 


| Designator        | Description                                                                 | Value     | Manufacturer Part Number | Case/Package | Quantity | Type       |
|------------------|-----------------------------------------------------------------------------|-----------|--------------------------|--------------|----------|------------|
| C9               | 100nF, 10V, X7R, ±10%, 0402, MLCC | 100nF     | CC0402KRX7R6BB104           |0402         | 1        | Capacitor  |
| C10, C11, C12    | 10uF, 10V, X5R, ±10%, 0603, MLCC | 10uF      | CL10A106KP8NNNC          | 0603         | 3        | Capacitor  |
| D9               | LED ORANGE 0603                                                             | ORANGE LED| XL-1608UOC-06            |0603         | 1        | LED        |
| D10              | GREEN LED (LED)                       | GREEN LED | XL-1608UGC-04    |0603         | 1        | LED        |
| J3               | 2P 1x2P 2.5mm 2.2A 1 Right Angle Through Hole ,P=2.5mm Headers| — | XY-XHB2.54-2A21        |  TH, P=2.5mm |  1        | Connector  |
| R5               | Resistor - 100 ohm, 1%, 0402                                                | 100R      | RC0402FR-07100RL           |0402         | 1        | Resistor   |
| R6, R7, R11, R12 | Resistor - 1 kohm, 1%, 0402                                                 | 1K        | RC0402FR-071KL           |0402         | 4        | Resistor   |
| R8               | 402Ohm, ±1%, 62.5mW, 0402, Chip Resistor                                    | 402R      | 0402WGF4020TCE           |0402         | 1        | Resistor   |
| R9               | Resistor - 0 ohm, 1%, 0402                                                  | 0R        | RC0402FR-070RL             |0402         | 1        | Resistor   |
| R10              | 0Ohm,125mW, ±1%, 0805, Resistor                                             | 0R        | 0805W8F0000T5E           | 0805         | 1        | Resistor   |
| U2               | Lithium Battery protection IC, SOT23-6 (4911) (DW01A) (C436931)             | DW01A     | DW01A                    |SOT23-6      | 1        | IC         |
| U3               | POWER SWITCH IC [TPS2113ADRBR] (C354512)                                    | —         | TPS2113ADRBR             | VSON-8       | 1        | IC         |
| U4               | Lithium Battery Charger, 1A, 5V, (3656) [TP4056] (SOP8)                     | —         | TP4056                   | SOP8         | 1        | IC         |
| U5               | Dual N-Channel -20V 6A 1V @ 250uA [FS8205A]                                 | —         | FS8205A                  | TSSOP-8      | 1        | IC         |




#### Part Designators 

Use the [component placement drawing](./images/Shrike_fi_designator.pdf) to locate the parts listed above.


> **Note:** You can solder either add-on yourself on the base version of Shrike-fi.




## Programming

Program the ESP32-S3 with MicroPython, Arduino, or the ESP SDK. Use Verilog for the FPGA, with the [open-source tools or Renesas Go Configure Software Hub](./tools_setup_guide.md).



## Powering the Board

The board can be powered using one of these two methods:

1. The USB Type-C port
2. Header 1 marked 5V and any of the GND pins on the board  

> **Note:** The board can be powered using the USB Type-C port or the header marked 5V. Do not power the board using both methods at the same time as this will damage the board.

Supply only 5 V through USB Type-C or the power header. The board has a voltage regulator that converts 5 V to 3.3 V for the ESP32-S3 and the FPGA.

The voltage on the PMOD connector is 3.3V.

:::
::::


