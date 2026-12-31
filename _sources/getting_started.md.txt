(getting_started)=

# Getting Started

This guide shows you how to blink the LEDs connected to the FPGA and MCU on a Shrike board.

You can program the microcontroller on Shrike using three methods:<br>

&emsp;**1. Arduino (C/C++)**  
&emsp;**2. MicroPython**
&emsp;**3. CircuitPython**

All are beginner-friendly, and you can switch between them anytime.  

Let's follow the steps and get Shrike up and running!

:::::::{tab-set}

::::::{tab-item} Arduino IDE

# Shrike with Arduino IDE

If you already know Arduino and love working with the Arduino IDE, you can continue using it with Shrike. You do not have to switch to MicroPython unless you want to.

Download the [Arduino IDE](https://www.arduino.cc/en/software/). On Ubuntu, you can also install it with:
```
sudo apt install arduino
```

### Step 1. Adding the board support for Shrike

Install board support for the host microcontroller on your Shrike variant.

Open **File → Preferences** and add the URL for your board under **Additional Boards Manager URLs**.

:::::{tab-set}

::::{tab-item} Shrike/Shrike-lite
:sync: Shrike/Shrike-lite

```
https://github.com/earlephilhower/arduino-pico/releases/download/global/package_rp2040_index.json
``` 

::::

::::{tab-item} Shrike-fi
:sync: Shrike-fi

```
https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json
``` 

::::

:::::


If another URL is already listed, separate the URLs with a comma.

<div align="center">

 <img src="./images/shrike_arduino/board_URL.png" alt="ADD BOARD URL" width="90%">

</div>



For details about the RP2040/RP2350 board package, see [Earle Philhower’s Arduino-Pico repository](https://github.com/earlephilhower/arduino-pico).

After adding the URL go to Tools->Boards->Board Manager in the Arduino IDE. 

:::::{tab-set}

::::{tab-item} Shrike/Shrike-lite
:sync: Shrike/Shrike-lite

Search for **pico** and install the package by Earle F. Philhower.


<div align="center">

 <img src="./images/shrike_arduino/board_manager.png" alt="ADD BOARD" width="90%">

</div>

::::

::::{tab-item} Shrike-fi
:sync: Shrike-fi

Search for **esp32** and install the package by Espressif Systems.

<!-- TODO: Add board manager image for ESP32. -->

::::

:::::





As we discussed earlier, in Shrike the micro-controller (RP/ESP32) is responsible for configuring the FPGA.  

To make this possible, we developed a simple mechanism: we store the FPGA bit-streams in the MCU's flash memory and retrieve them whenever we need to configure the FPGA. To do this we will need to use a file system called LittleFS.

### Step 2. Adding the LittleFS Tool

The LittleFS library in Arduino allows you to store, load, and update the bitstream in the flash memory through the microcontroller.

Download the latest ZIP from the [LittleFS uploader releases](https://github.com/earlephilhower/arduino-littlefs-upload/releases).


Follow the [Arduino IDE 2.x installation guide](https://randomnerdtutorials.com/arduino-ide-2-install-esp32-littlefs/) to install the uploader.

The guide also applies to RP2040 boards.

Restart the Arduino IDE to load the tool.

<!-- TODO: Update this image. -->

For more details on the LittleFS tool checkout this [repository](https://github.com/earlephilhower/arduino-littlefs-upload).



### Step 3. Installing the Shrike Library 

The Arduino library developed by Vicharak takes care of configuring the FPGA for you. You can install it directly from the Arduino IDE's Library Manager, just search for **"Shrike"** and install the **Shrike** library.


<!-- TODO: Update this image --> 

<div align="center">

 <img src="./images/shrike_arduino/shrike_lib.png" alt="ADD SHRIKE lib" width="90%">

</div>


### Step 4. Programming the FPGA from Arduino IDE

The first bitstream blinks the FPGA LED.

Open **Shrike → shrike_flash** from the Arduino IDE examples and save a copy. Inside the new sketch folder, create a subfolder named `data` (lowercase).

Save the [LED blink bitstream](https://raw.githubusercontent.com/vicharak-in/shrike/main/test/bitstreams/v1_4/led_blink.bin) in the `data` subfolder.

To build your own design, follow [Generating Your First Bitstream](./generating_your_first_bitstream.md).

Compile the sketch in the Arduino IDE.

For the first Arduino upload, or after programming the board with another tool, hold the boot button while connecting the board to your computer.

:::::{tab-set}

::::{tab-item} Shrike/Shrike-lite
:sync: Shrike/Shrike-lite

Under **Tools**, select **VICHARAK Shrike Lite** or **VICHARAK Shrike**, as appropriate. Set flash size to 4 MB (2 MB sketch, 2 MB filesystem) and CPU speed to 125 MHz.

::::

::::{tab-item} Shrike-fi
:sync: Shrike-fi

Under **Tools**, select **Generic ESP32-S3** and set flash size to 8 MB (4 MB sketch, 4 MB filesystem).

::::

:::::
Press **Ctrl+Shift+P** to open the command palette.

Search for Build LittleFS command and run it. 

After that in the same menu look for Upload LittleFS command and run that too. 

Once both commands finish, upload the sketch.

The blue FPGA LED should blink.


> Thanks to [Earle Philhower](https://github.com/earlephilhower/) for the RP2040/RP2350 board support and the LittleFS uploader.


::::::

::::::{tab-item} MicroPython

# Shrike with MicroPython

The custom Shrike MicroPython firmware includes the `shrike.py` library for configuring the FPGA.



### 1. Uploading the Shrike firmware

:::::{tab-set}

::::{tab-item} Shrike/Shrike-lite
:sync: Shrike/Shrike-lite


1. Download the binary corresponding to your board version from [Shrike releases](https://github.com/vicharak-in/shrike/releases/)
2. Hold the boot button on the board and connect it to your computer. The board appears as a storage device.
3. Drag the downloaded UF2 file onto that device.
4. The device disconnects when the transfer finishes.


This [video demonstrates a UF2 upload on a similar board](https://www.youtube.com/watch?v=os4mv_8jWfU).


#### Shrike Mass Storage Device 

After restarting, the board appears as both a storage device and a serial device. Save bitstreams on the storage device.

The default volume ID is `5221-0000`.
To rename the volume in Windows, right-click it and select **Rename**. On Linux, see [Renaming a FAT16 volume](https://superuser.com/questions/223527/renaming-a-fat16-volume).

::::

::::{tab-item} Shrike-fi
:sync: Shrike-fi

1. Download the binary corresponding to your board version from [Shrike releases](https://github.com/vicharak-in/shrike/releases/).

2. Install esptool with `pip install esptool`.
   If needed, [create and activate a Python virtual environment](https://docs.python.org/3/library/venv.html) first.

3. Erase the flash with `python -m esptool erase_flash`.

4. Write the downloaded firmware to the ESP32-S3:

```
python -m esptool --chip esp32s3 -b 460800 --before default_reset --after hard_reset write_flash --flash_mode dio --flash_size 4MB --flash_freq 80m 0x0 firmware.bin
```



::::

:::::



### 2. Get the LED blink bitstream

Download `led_blink.bin` for your board revision from the [test bitstreams](https://github.com/vicharak-in/shrike/tree/main/test/bitstreams).


### 3. Install Thonny

This guide uses Thonny. To work from a terminal, follow the [Shrike CLI Guide](./shrike_cli_guide.md).

Download and install [Thonny](https://thonny.org/).


Open Thonny and connect the board without holding the boot button.
   1. Select the board in the bottom right of the Thonny window.
   2. Open the Files view to see the board’s filesystem.

### 4. Flashing the bitstream 

In Thonny’s Files pane, locate `led_blink.bin` on your computer.
Right-click the file and upload it to the board.

To configure the FPGA, pass the uploaded filename to this function:

```
    shrike.flash("<your_bitstream_name>.bin")
```

:::{note}

For a custom project, use `bitstream_spi.bin` from the open-source flow, or `FPGA_bitstream_MCU.bin` from the Go Configure build’s bitstream folder. You can rename the file after copying it.

:::

In Thonny, create a new Python file with the following contents:

```
    import shrike
    shrike.flash("led_blink.bin")
```

Save the file to your board and run it. To run it automatically at startup, name it `main.py`.



::::::

::::::{tab-item} CircuitPython

# Shrike with CircuitPython

Adafruit’s CircuitPython is based on MicroPython and runs on microcontroller boards.

Shrike’s custom CircuitPython build includes a library for configuring the FPGA.

### 1. Uploading the Shrike binary

1. Download the binary corresponding to your board version from [Shrike releases](https://github.com/vicharak-in/shrike/releases/).
2. Hold the boot button on the board and connect it to your computer. The board appears as a storage device.
3. Drag the downloaded UF2 file onto that device.
4. The device disconnects when the transfer finishes.


This [video demonstrates a UF2 upload on a similar board](https://www.youtube.com/watch?v=os4mv_8jWfU).


### 2. Get the LED blink bitstream

Download `led_blink.bin` for your board revision from the [test bitstreams](https://github.com/vicharak-in/shrike/tree/main/test/bitstreams).


Copy the downloaded bitstream to the board’s storage volume.

### 3. Install Thonny

Download and install [Thonny](https://thonny.org/).


Open Thonny, connect the board without holding the boot button, and select it in the bottom right of the window.

### 4. Flashing the bitstream 

The Shrike library can configure and reset the FPGA.


To configure the FPGA, pass the bitstream filename to this function:

```
    shrike.flash("<your_bitstream_name>.bin")
```

The test bitstream is named `led_blink.bin`.

:::{note}

For a custom project, use `bitstream_spi.bin` from the open-source flow, or `FPGA_bitstream_MCU.bin` from the Go Configure build’s bitstream folder. You can rename the file after copying it.

:::

In Thonny, create a new Python file with the following contents:

```
    import shrike
    shrike.flash("led_blink.bin")
```

Save the file to your board and run it. To run it automatically at startup, name it `main.py`.



::::::


:::::::