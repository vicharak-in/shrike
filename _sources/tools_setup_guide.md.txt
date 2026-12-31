(tools_setup_guide)=

# Setting Up the Tools for Shrike

Shrike boards pair a Renesas SLG47910 ForgeFPGA with a host microcontroller.

Set up these tools on your computer:

1. An FPGA flow: the open-source tools, or Renesas Go Configure Software Hub
2. Thonny IDE for working with MicroPython on the microcontroller


## 1. Setting Up the FPGA Tools

Choose one of the two flows. Both make a bitstream that the board loads in the same way.

:::::{tab-set}

::::{tab-item} Open source
:sync: open-source

The open-source flow uses [Yosys](https://github.com/YosysHQ/yosys) for synthesis and a version of [nextpnr](https://github.com/Project-Inkwell/nextpnr) that supports the SLG47910 for placement and routing. The [open-shrike](https://github.com/Project-Inkwell/open-shrike) project ties them together. You do not need an account.

:::{note}

Thank you to [Project Inkwell](https://github.com/Project-Inkwell) and the [open-shrike](https://github.com/Project-Inkwell/open-shrike) contributors. They built the open-source flow for the SLG47910 and made it available to everyone.

:::

 1. Clone open-shrike with its submodules:

    ```
    git clone --recurse-submodules https://github.com/Project-Inkwell/open-shrike
    cd open-shrike
    ```

 2. Choose how to run the tools.

    **In a container:** install [Podman](https://podman.io) or [Docker](https://www.docker.com). The first build sets up the tools for you.

    **Directly on your computer:** install Yosys 0.70 or newer, for example from the [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build/releases). Then install the build tools and build nextpnr once. On Ubuntu:

    ```
    sudo apt install build-essential cmake ninja-build python3 libeigen3-dev \
        libboost-dev libboost-filesystem-dev libboost-program-options-dev \
        libboost-thread-dev libboost-iostreams-dev
    ./forgefpga-flow/install-native.sh
    ```

    The nextpnr in the OSS CAD Suite does not support the SLG47910, so this step is needed even if you already have the suite.

 3. Build the blink example to check the setup:

    ```
    make EXAMPLE=blink
    ```

    If you did not choose a container, add `ENGINE=native`. The build ends with `Bitstream ready: build/blink/bitstream_spi.bin`.

::::

::::{tab-item} Renesas Go Configure
:sync: renesas

Renesas provides Go Configure Software Hub free of charge. You need a Renesas account to download it.


 1. Open the [Go Configure Software Hub download page](https://www.renesas.com/en/software-tool/go-configure-software-hub).

    <div align="center">
    
     <img src="./images/tools_setup/goconfig_landing_page.png" alt="Go Configure Software Hub" width="80%">
    
    </div>

 2. Select the download for your operating system.
   
     <div align="center">
    
     <img src="./images/tools_setup/software_OS.png" alt="Go Configure Software Hub" width="80%">
    
    </div>

 3. Sign in or select **Register** to create an account.

    <div align="center">
    
     <img src="./images/tools_setup/renesas_login.png" alt="Go Configure Software Hub" width="80%">
    
    </div>

 4. If you registered, complete the form and verify your email address.

    <div align="center">
    
     <img src="./images/tools_setup/renesas_register.png" alt="Go Configure Software Hub" width="80%">
    
    </div>

 5. Return to the download page and sign in. If the download does not start automatically, select the link again.

 6. Run the installer on your computer.

::::

:::::


## 2. Setting up Thonny IDE

Use Thonny to run MicroPython programs on the board’s microcontroller.

 1. Visit the [Thonny website](https://thonny.org/).

    <div align="center">
    
     <img src="./images/tools_setup/thonny.png" alt="Thonny download page" width="80%">
    
    </div>

 2. Download and install the version for your operating system.


On Debian, Raspbian, Ubuntu, or Mint, you can install Thonny with `sudo apt install thonny`.
