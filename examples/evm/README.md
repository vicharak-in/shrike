# Electronic Voting Machine (EVM)

| **Project Information** | **Details**                                              |
|-------------------------|----------------------------------------------------------|
| Uses MCU                | Yes                                                      |
| External Hardware       | 6 tactile push-buttons and 6 pull-down resistors (10 kΩ) |
| Target FPGA             | Shrike FPGA                                              |

## 1. Overview

This project implements a Electronic Voting Machine (EVM) on the Shrike FPGA.

The module:

- Cleans button signals so one press always counts as a single vote.
- Supports a configurable number of candidates (`NUM_CANDIDATES`) and vote limit (`VOTE_WIDTH`).
- Operates in two modes: Voting Mode and Result Mode.
- Rejects invalid votes if two candidate buttons are pressed at the exact same time.
- Sends the live vote count to the computer screen (Arduino Serial Monitor) using UART.

### Compatibility

| Board                | Renesas | Open source |
| -------------------- | ------- | ----------- |
| Shrike-Lite (RP2040) | ⬜ Untested | ❌ Does not build yet |
| Shrike (RP2350)      | ⬜ Untested | ❌ Does not build yet |
| Shrike-fi (ESP32-S3) | ⬜ Untested | ❌ Does not build yet |

## 2. Hardware Setup

The Electronic Voting Machine uses six push-buttons connected to the Shrike-Lite board on a breadboard. Each button is connected to 3.3V on one leg, and to the FPGA pin plus a 10 kΩ pull-down resistor to GND on the output leg.

### 2.1 Push-Button Interface

Connect the push-buttons to the following Shrike-Lite pins:

| **Push-Button**  | **Shrike-Lite Pin** | **FPGA GPIO (I/O Planner)** | **Function**                                 |
|------------------|---------------------|-----------------------------|----------------------------------------------|
| Reset Button     | F7                  | `GPIO7_IN` (`rst`)              | Resets all candidate vote counts to 000      |
| Mode Button      | F2                  | `GPIO2_IN` (`mode`)             | Switches between Voting Mode and Result Mode |
| Candidate 1 (C1) | F1                  | `GPIO1_IN` (`vote_btn[0]`)    | Adds +1 vote to Candidate 1                  |
| Candidate 2 (C2) | F0                  | `GPIO0_IN` (`vote_btn[1]`)    | Adds +1 vote to Candidate 2                  |
| Candidate 3 (C3) | F18                 | `GPIO18_IN` (`vote_btn[2]`)   | Adds +1 vote to Candidate 3                  |
| Candidate 4 (C4) | F17                 | `GPIO17_IN` (`vote_btn[3]`)   | Adds +1 vote to Candidate 4                  |

### 2.2 Internal FPGA & MCU Connections

No external wires are needed for UART or the status LED:

| **Function**        | **FPGA GPIO**  | **Connected To**        | **Description**                                       |
|---------------------|----------------|-------------------------|-------------------------------------------------------|
| UART TX (`uart_tx`)   | GPIO4_OUT (F4) | RP2040 GPIO1 (UART0 RX) | Sends vote results from FPGA to RP2040 Serial Monitor |
| Mode LED (`mode_led`) | GPIO16_OUT     | Onboard FPGA LED        | Blinking = Voting Mode; Solid ON = Result Mode        |
| System Clock (`clk`)  | OSC_CLK        | Internal 50 MHz Clock   | Runs the FPGA logic                                   |

## 3. Quick Start (Pre-Built Bitstream)

This project can be tested using the pre-built FPGA bitstream and the Arduino sketch.

### 3.1 FPGA & Firmware

1. Connect your Shrike-Lite board to the computer using a USB Type-C cable.
2. Place the bitstream file inside the Arduino sketch `data/` folder.
3. In Arduino IDE, press Ctrl + Shift + P and click Upload LittleFS to Pico/ESP8266/ESP32.
4. Click Upload in Arduino IDE to upload the Arduino sketch (`evm_shrike.ino`).
5. Open the Serial Monitor at 115200 baud.

### 3.2 Expected Behavior

- **Voting Mode:** The onboard FPGA LED blinks once per second. Pressing any candidate button (F1, F0, F18, F17) adds 1 vote to that candidate.
- **Result Mode:** Pressing the Mode button (F2) turns the onboard FPGA LED solid ON, locks the vote counters, and prints the results on the Serial Monitor every second.
- **Reset:** Pressing the Reset button (F7) clears all counts back to 000 and returns to Voting Mode.

## 4. Build From Source

### FPGA with the open-source tools

This example does not build with the open-source flow yet: the design needs 869 LUT cells and the chip has 560. Use Go Configure. See the [status of all examples](../../utils/open_flow/README.md#status).

### 4.1 FPGA with Renesas Go Configure

1. Open the FPGA project in **Go Configure Software Hub (GCSH)** and select **SLG47910V (Rev BB)**.
2. Add the Verilog code into `ffpga/src/main.v`.
3. Click **Synthesize** and assign the pins in the **I/O Planner**.
4. Click **Generate Bitstream**.
5. Copy the generated bitstream from `ffpga/build/bitstream/FPGA_bitstream_MCU.bin` into the Arduino sketch `data/` folder.

### 4.2 Arduino Firmware

1. Open the Arduino sketch evm_shrike/`evm_shrike.ino`.
2. Select **Board:** Vicharak Shrike-Lite and **Flash Size:** 4MB (Sketch: 2MB, FS: 2MB).
3. Upload the bitstream using **Upload LittleFS**, then upload the Arduino sketch.
4. Open the **Serial Monitor** (115200 baud) to view the voting results.

## 5. How It Works

The Electronic Voting Machine is built using three simple blocks inside the FPGA:
1. **Button Cleaner (`button_debouncer`):** Mechanical push-buttons vibrate when pressed. This block waits 10 ms for the button press to settle and produces a single clean pulse so one press never counts multiple times.
2. **Vote Counter & Mode Controller (`main`):** In **Voting Mode**, each candidate's counter increases by 1 when their button is pressed. If two buttons are pressed together, the vote is ignored. Pressing the Mode button toggles the machine into **Result Mode**, which locks the counters so no new votes can be added.
3. **UART Result Sender (`uart_tx`):** In **Result Mode**, the FPGA converts each candidate's vote count into readable text (`C1:004 C2:002 ...`) and sends it over pin GPIO4 (F4) to the RP2040 microcontroller, which displays it on the computer's Serial Monitor.

## 6. Expected Output

### Sample Serial Output

![Sample Serial Monitor output](images/serial_output.png)
