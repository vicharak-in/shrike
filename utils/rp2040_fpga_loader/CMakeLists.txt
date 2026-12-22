# SPDX-License-Identifier: GPL-2.0-only
#
# RAM build (default):   cmake -B build -DPICO_SDK_PATH=/path/to/pico-sdk
# Flash build (.uf2):    cmake -B build -DPICO_SDK_PATH=/path/to/pico-sdk -DBITSTREAM=/path/to/design.bin
cmake_minimum_required(VERSION 3.13)

if(NOT DEFINED PICO_SDK_PATH AND DEFINED ENV{PICO_SDK_PATH})
    set(PICO_SDK_PATH $ENV{PICO_SDK_PATH})
endif()
set(PICO_BOARD pico)
include(${PICO_SDK_PATH}/pico_sdk_init.cmake)

project(shrike_fpga_loader C CXX ASM)
pico_sdk_init()

set(BITSTREAM "" CACHE FILEPATH "SPI .bin to embed (flash build); empty = RAM build")

if(BITSTREAM)
    # Flash build: bitstream compiled into a normal .uf2
    get_filename_component(BITSTREAM_ABS "${BITSTREAM}" ABSOLUTE)
    add_executable(shrike_fpga_loader_flash main.c bitstream.S)
    set_source_files_properties(bitstream.S PROPERTIES
        COMPILE_DEFINITIONS "BITSTREAM_FILE=\"${BITSTREAM_ABS}\""
        OBJECT_DEPENDS "${BITSTREAM_ABS}")
    target_compile_definitions(shrike_fpga_loader_flash PRIVATE EMBEDDED_BITSTREAM=1)
    target_link_libraries(shrike_fpga_loader_flash pico_stdlib hardware_spi hardware_watchdog)
    pico_enable_stdio_usb(shrike_fpga_loader_flash 1)
    pico_enable_stdio_uart(shrike_fpga_loader_flash 0)
    pico_add_extra_outputs(shrike_fpga_loader_flash)
else()
    # RAM build: no_flash image, bitstream patched in by shrike_lite_load.py
    add_executable(shrike_fpga_loader_ram main.c)
    pico_set_binary_type(shrike_fpga_loader_ram no_flash)
    target_link_libraries(shrike_fpga_loader_ram pico_stdlib hardware_spi hardware_watchdog)
    pico_enable_stdio_usb(shrike_fpga_loader_ram 1)
    pico_enable_stdio_uart(shrike_fpga_loader_ram 0)
    pico_add_extra_outputs(shrike_fpga_loader_ram)
endif()
