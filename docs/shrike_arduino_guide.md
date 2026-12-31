(shrike_arduino_guide)=

# Using Shrike with the Arduino IDE

Use the Arduino IDE to program the RP2040 or RP2350. To generate FPGA bitstreams, use the [open-source tools or Renesas Go Configure Software Hub](./tools_setup_guide.md).

Download the [Arduino IDE](https://www.arduino.cc/en/software/). On Ubuntu, you can also install it with:
```
sudo apt install arduino
```

## Step 1. Adding the board support for RP2350/RP2040

Open **File → Preferences** and add this URL under **Additional Boards Manager URLs**:
```
https://github.com/earlephilhower/arduino-pico/releases/download/global/package_rp2040_index.json
``` 

<div align="center">

 <img src="./images/shrike_arduino/board_URL.png" alt="ADD BOARD URL" width="90%">

</div>

If another URL is already listed, separate the URLs with a comma.

See the [Arduino-Pico repository](https://github.com/earlephilhower/arduino-pico) for details about the board package.

Open Boards Manager in the Arduino IDE.
Search for **pico** and install the package by Earle F. Philhower.

<div align="center">

 <img src="./images/shrike_arduino/board_manager.png" alt="ADD BOARD" width="90%">

</div>

## Step 2. Adding the Little-FS Tool

Download the ZIP from the [PicoLittleFS releases](https://github.com/earlephilhower/arduino-pico-littlefs-plugin/releases/).

Extract the ZIP into the tools folder of your Arduino sketchbook.

On Windows, look for your Arduino sketchbook on the C: drive. On Linux, it is usually in your home directory.

The installed file should be at `tools/PicoLittleFS/tool/picolittlefs.jar` inside your sketchbook.

Restart the Arduino IDE and look for PicoLittleFS in the Tools menu.


For details, see the [PicoLittleFS repository](https://github.com/earlephilhower/arduino-pico-littlefs-plugin).

## Step 3. Installing the Shrike Library

Open Library Manager in the Arduino IDE and search for **Shrike**.

<div align="center">

 <img src="./images/shrike_arduino/shrike_lib.png" alt="ADD SHRIKE lib" width="90%">

</div>

Install the library named **Shrike**.

## Step 4. Programming the FPGA from the Arduino IDE

Open **Shrike → shrike_flash** from the IDE examples and save a copy. Create a subfolder named `data` (lowercase) inside the saved sketch folder.

Save the [LED blink bitstream](https://raw.githubusercontent.com/vicharak-in/shrike/main/test/bitstreams/v1_4/led_blink.bin) in that subfolder.

To build your own design, see [Generating Your First Bitstream](./generating_your_first_bitstream.md).

Compile the sketch in the Arduino IDE.

For the first Arduino upload, or after programming the board with another tool, hold the boot button while connecting the board to your computer.

Upload the sketch.

The blue FPGA LED should blink.



> Thanks to [Earle Philhower](https://github.com/earlephilhower/) for the RP2040/RP2350 board support and the LittleFS tool.
