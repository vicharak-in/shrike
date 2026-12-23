/* SPDX-License-Identifier: GPL-2.0-only */
/*
 * Shrike Lite (RP2040 + SLG47910) bare-metal FPGA loader, Pico SDK.
 *
 * Two build flavours from this one file (see CMakeLists.txt / README.md):
 *   - RAM:   no_flash image with a bitstream slot that shrike_lite_load.py
 *            patches in before the image is run from SRAM (flash untouched).
 *   - FLASH: -DEMBED_BITSTREAM=1, bitstream compiled in with .incbin; a normal
 *            .uf2 that configures the FPGA at every boot.
 */
#include <stdint.h>
#include <stdio.h>
#include "pico/stdlib.h"
#include "hardware/spi.h"
#include "hardware/watchdog.h"

#define PIN_MISO 0
#define PIN_SS   1
#define PIN_SCK  2
#define PIN_MOSI 3
#define PIN_LED  4   /* RP2040 user LED */
#define PIN_PWR  12  /* FPGA power enable */
#define PIN_EN   13  /* FPGA enable */

#define SPI_BAUD 1000000

#ifndef BS_MAX
#define BS_MAX 65536 /* capacity of the RAM slot */
#endif

#ifdef EMBEDDED_BITSTREAM
extern const uint8_t bitstream_start[], bitstream_end[];
#else
/*
 * Slot patched by shrike_lite_load.py: magic 'SHRK', u32 reboot_secs, u32 len,
 * then the bitstream. len == 0 means "not patched".
 */
struct slot {
    uint32_t magic, reboot_secs, len;
    uint8_t data[BS_MAX];
};
volatile struct slot slot __attribute__((used)) = { 0x4B524853u, 0, 0, { 0 } };
#endif

static void out(uint pin, bool v)
{
    gpio_init(pin);
    gpio_set_dir(pin, GPIO_OUT);
    gpio_put(pin, v);
}

static void fpga_configure(const uint8_t *bs, size_t len)
{
    /*
     * Power-cycle the FPGA twice: SS, EN and PWR low (FPGA off, SS low selects
     * configuration mode) for 100 ms, then EN and PWR high for 100 ms. On this
     * board a single cycle is only reliable on the first load after a USB
     * power-up; after that the fabric can come up configured but with its
     * GPIO outputs frozen. A second cycle fixes it (20/20 loads in testing of
     * the shrike-usb-dfu loader); why is not understood.
     */
    out(PIN_SS, 0); out(PIN_EN, 0); out(PIN_PWR, 0);
    for (int cycle = 0; cycle < 2; cycle++) {
        gpio_put(PIN_SS, 0); gpio_put(PIN_EN, 0); gpio_put(PIN_PWR, 0);
        sleep_ms(100);
        gpio_put(PIN_EN, 1); gpio_put(PIN_PWR, 1);
        sleep_ms(100);
    }
    /* SS high for 2 ms, then low: FPGA ready for the stream */
    gpio_put(PIN_SS, 1);
    sleep_us(2000);
    gpio_put(PIN_SS, 0);

    spi_init(spi0, SPI_BAUD);
    spi_set_format(spi0, 8, SPI_CPOL_0, SPI_CPHA_0, SPI_MSB_FIRST);
    gpio_set_function(PIN_SCK, GPIO_FUNC_SPI);
    gpio_set_function(PIN_MOSI, GPIO_FUNC_SPI);
    gpio_set_function(PIN_MISO, GPIO_FUNC_SPI);
    spi_write_blocking(spi0, bs, len);

    gpio_put(PIN_SS, 1);
    sleep_ms(100);

    /* hand SCK/MOSI/MISO/SS back as plain inputs; the FPGA design owns them now */
    spi_deinit(spi0);
    gpio_init(PIN_SCK); gpio_init(PIN_MOSI); gpio_init(PIN_MISO); gpio_init(PIN_SS);
}

int main(void)
{
    stdio_init_all();
    out(PIN_LED, 1);
#ifdef EMBEDDED_BITSTREAM
    const uint8_t *bs = bitstream_start;
    size_t len = (size_t)(bitstream_end - bitstream_start);
    uint32_t reboot_secs = 0;
#else
    const uint8_t *bs = (const uint8_t *)slot.data;
    size_t len = slot.len;
    uint32_t reboot_secs = slot.reboot_secs;
    if (len == 0 || len > BS_MAX) {
        /* nothing patched in: fast blink, do not touch the FPGA */
        for (;;) { gpio_put(PIN_LED, 1); sleep_ms(100); gpio_put(PIN_LED, 0); sleep_ms(100); }
    }
#endif
    fpga_configure(bs, len);
    printf("shrike loader: configured FPGA with %u bytes\n", (unsigned)len);

    uint32_t t0 = to_ms_since_boot(get_absolute_time());
    for (;;) {  /* slow blink = done */
        gpio_put(PIN_LED, 1); sleep_ms(500);
        gpio_put(PIN_LED, 0); sleep_ms(500);
        if (reboot_secs && to_ms_since_boot(get_absolute_time()) - t0 > reboot_secs * 1000u)
            watchdog_reboot(0, 0, 0); /* back into whatever is on flash */
    }
}
