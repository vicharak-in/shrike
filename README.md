# Shrike <a href="https://certification.oshwa.org/in000110.html"><picture><source media="(prefers-color-scheme: dark)" srcset="./asset/oshw_IN000110_white.svg"><img align="right" src="./asset/oshw_IN000110.svg" width="60" alt="Shrike-lite is OSHWA certified open source hardware, IN000110"></picture></a>

![image](./asset/shrike_cover.svg)

Shrike is a family of low-cost development boards that pair an FPGA with a host microcontroller.
The family includes three boards:

1. Shrike-lite (FPGA with RP2040) 
2. Shrike      (FPGA with RP2350)
3. Shrike-fi   (FPGA with ESP32-S3) 

Shrike-lite is [OSHWA certified open source hardware (IN000110)](https://certification.oshwa.org/in000110.html).

More variants are in development.

We usually work on very complex FPGA-based projects built around [Vaaman](https://vicharak.in/vaaman) and its upcoming series. However, Shrike is a passion project at Vicharak, driven by our love for engineering across both embedded microcontrollers and FPGAs.

Our goal is to make FPGAs accessible to everyone by offering robust toolchains, high-quality hardware, and strong ecosystem support. We’re committed to keeping the hardware prices extremely low, and every piece of software for Shrike will be completely open-source.

We designed Shrike for learners, makers, and hobbyists who want to explore FPGAs, reconfigurable computing, and heterogeneous computing.

We invite contributors from all over the world to join us in this mission. Together, let’s make FPGA technology truly accessible to all. 

### Get the Hardware 

The Vicharak Store ships Shrike-lite worldwide. See the listings below for each board’s availability.


#### 1. [Shrike-lite](https://store.vicharak.in/?product=shrike&post_type=product&name=shrike&v=13b5bfe96f3e)

#### 2. [Shrike](https://www.crowdsupply.com/vicharak/shrike)

#### 3. [Shrike-fi](https://store.vicharak.in/?product=v002743)

### Board-Level Block Diagram

<div align="center">

![shrike](./asset/shrike_block.svg)

</div>


### Key Features

| **Feature**                          | **Shrike**             | **Shrike-lite**        |**Shrike-fi**       |
|:-----------------------------------:|:-----------------------:|:----------------------:|:------------------:|
| FPGA                                | 1120 × 5-input LUTs     | 1120 × 5-input LUTs    | 1120 × 5-input LUTs|
| MCU                                 | RP2350                  | RP2040                 | ESP32-S3           |
| PMOD Compatible Connector           | ✅                      | ✅                     | ✅                 |
| Breadboard Compatible               | ✅                      | ✅                     | ✅                 |
| FPGA ↔ MCU IO Interface             | ✅                      | ✅                     | ✅                 |  
| Flash (QSPI)                        | 4 MB                    | 4 MB                   | 8 MB               |
| User LEDs                           | 2                       | 2                      | 2                  |
| USB Type-C (Power & Programming)    | ✅                      | ✅                     | ✅                 |
| WiFi                                | ❌                      | ❌                     | ✅                 |
| BLE                                 | ❌                      | ❌                     | ✅                 |
| Optional Add-on Features                                                                                    |
| PSRAM (QSPI) (optional)           | ❌                      | ❌                     | Up to 8 MB          |
| Onboard BMS (optional)           | ❌                      | ❌                     | ✅                 |


#### **Note**

The base Shrike-fi ships without the optional PSRAM and battery management components.
You can solder them yourself using the [parts list and placement guide](https://vicharak-in.github.io/shrike/hardware_overview.html#optional-add-on).

### Check out 
 1. [Documentation](https://vicharak-in.github.io/shrike/index.html)
 2. [Pinouts](https://vicharak-in.github.io/shrike/shrike_pinouts.html)
 3. [FPGA–MCU interconnect](https://vicharak-in.github.io/shrike/shrike_pinouts.html#fpga-rp2040-rp2350-communication-pin-outs)



## Shrike Projects

Want to see what people have built with Shrike or show off your own build?

Check out **[shrike_projects](https://github.com/vicharak-in/shrike_projects)**.

Each design in the [examples folder](examples/) teaches one concept. If you’ve built a project of your own, share it in the projects repository.

Not sure which repo your contribution belongs in? See the
[classification criteria](EXAMPLE_OR_PROJECT.md).


## 📫 Join our communities
  
   [<img src="./asset/discord-icon.svg" width="10%"/>](https://discord.com/invite/EhQy97CQ9G)  &nbsp; [<img src="./asset/x_icon.png" width="10%"/>](https://x.com/Vicharak_In)  &nbsp; [<img src="./asset/vicharak_icon.png" width="10%"/>](https://discuss.vicharak.in/)  &nbsp; [<img src="https://img.icons8.com/color/48/000000/linkedin.png" width="10%"/>](https://www.linkedin.com/company/vicharak-in)  &nbsp; [<img src="./asset/reddit_icon.jpeg" width="10%"/>](https://www.reddit.com/r/Vicharak/)  &nbsp;

Join the Shrike community to pitch ideas and share what you’ve built.

## Contribution Guidelines

We welcome contributions. Fork the repository, test your changes, and open a pull request. See the [contribution guide](./CONTRIBUTING.md) for details.


### What can I contribute?

Share projects, examples, or utilities you’ve built for Shrike.

We also post [bounties](./bounty.md) from time to time.

## Acknowledgements

The open-source FPGA flow for Shrike comes from [open-shrike](https://github.com/Project-Inkwell/open-shrike) by [Project Inkwell](https://github.com/Project-Inkwell). Thank you to its authors and contributors for making it possible to build for Shrike with open-source tools only. See [how to build the examples with it](./utils/open_flow/README.md).

## LICENSE 

### Software

This project’s software is licensed under the GNU General Public License v2.0 (GPL-2.0).
See the [LICENSE](./LICENSE.md) for details.

### Hardware

This project’s hardware designs (HDL/RTL, schematics, PCB files, constraints, etc.) are licensed under the CERN Open Hardware License v1.2.
See [LICENSE_HW](./LICENSE_HW.md) for details.

