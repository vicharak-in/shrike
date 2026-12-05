(shrike_pinouts)=

# Shrike Board Pinouts


::::{tab-set}
:::{tab-item} Shrike/Shrike-lite

<div align="center">

 <img src="./images/shrike_pinouts.svg" alt="shrike" width="100%">

</div>


## FPGA RP2040/RP2350 Communication Pin-outs

Eight signals connect the RP2040/RP2350 and the FPGA. EN and PWR control FPGA reset and initialization, leaving six signals for I/O.

Four pins carry configuration data during programming and serve as I/O afterward. You can probe them at the test pads on top of the board.

FPGA pins 17 and 18 also connect to the I/O header. The onboard 0 Ω resistors determine their connection to the MCU. See the schematic for details.

By default, these resistors connect FPGA pins 17 and 18 to MCU pins 14 and 15, as shown below. Avoid using those header pins as independent I/O with the resistors fitted.


### User LEDs

Shrike and Shrike-lite each have two user LEDs:

 * MCU LED - RP2040/RP2350 - GPIO04
 * FPGA                      GPIO16

### FPGA CPU Interconnect Pin-outs 

<div align="center">


| FPGA PIN | RP2350/RP2040 PIN |       RP2350/RP2040         |       FPGA             |
|----------|-------------|----------------------|------------------------|
| EN       | 13          | GPIO                 | EN (Enable)            |
| PWR      | 12          | GPIO                 | PWR                    |
| 3        | 2           | GPIO                 | SPI_SCLK               |
| 4        | 1           | UART RX / GPIO       | SPI_SS                 |
| 5        | 3           | GPIO                 | SPI_SI (MOSI)          |
| 6        | 0           | UART TX / GPIO       | SPI_SO (MISO) / CONFIG |
| 18       | 14          | GPIO / I2C 1 SDA     | GPIO                   |
| 17       | 15          | GPIO / I2C 1 SCL     | GPIO                   |
 
</div>


:::


:::{tab-item} Shrike-fi

<div align="center">

 <img src="./images/shrike_fi_pinouts.svg" alt="shrike fi pinouts" width="100%">

</div>


## FPGA ESP32 Communication Pin-outs

Six signals connect the ESP32-S3 and the FPGA. EN and PWR control FPGA reset and initialization, leaving four signals for I/O.

These four pins carry configuration data during programming and serve as I/O afterward. You can probe them at the test pads on top of the board.


### User LEDs

Shrike-fi has two user LEDs:

 * MCU LED - ESP32S3 - GPIO21
 * FPGA                GPIO16

### FPGA CPU Interconnect Pin-outs 

<div align="center">


| FPGA PIN | ESP32 PIN   | ESP32         |       FPGA             |
|----------|-------------|---------------|------------------------|
| EN       | 9           | GPIO          | EN (Enable)            |
| PWR      | 8           | GPIO          | PWR                    |
| 3        | 12          | GPIO          | SPI_SCLK               |
| 4        | 10          | GPIO          | SPI_SS                 |
| 5        | 11          | GPIO          | SPI_SI (MOSI)          |
| 6        | 13          | GPIO          | SPI_SO (MISO) / CONFIG |
 
</div>




:::
::::

