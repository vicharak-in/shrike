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
#include "hardware/watchdog.h"

#define PIN_MISO 0
#define PIN_SS   1
#define PIN_SCK  2
#define PIN_MOSI 3
#define PIN_LED  4   /* RP2040 user LED */
#define PIN_PWR  12  /* FPGA power enable */
#define PIN_EN   13  /* FPGA enable */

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
    gpio_put(pin, v);          /* latch first, then drive: no glitch on a pin that is already an output */
    gpio_set_dir(pin, GPIO_OUT);
    gpio_set_function(pin, GPIO_FUNC_SIO);
}

static void float_in(uint pin)
{
    gpio_init(pin);            /* SIO, input */
    gpio_disable_pulls(pin);
}

/* wait for MISO (FPGA GPIO6, "CONFIG") to reach `level`; false on timeout */
static bool wait_config(bool level, uint32_t limit_us)
{
    absolute_time_t t0 = get_absolute_time();
    for (;;) {
        if (gpio_get(PIN_MISO) == level) return true;
        if (absolute_time_diff_us(t0, get_absolute_time()) > (int64_t)limit_us) return false;
    }
}

static void clock_bit(bool mosi)   /* mode 0, roughly 300 kHz */
{
    gpio_put(PIN_MOSI, mosi); sleep_us(1);
    gpio_put(PIN_SCK, 1); sleep_us(1);
    gpio_put(PIN_SCK, 0); sleep_us(1);
}

/*
 * Reset the FPGA and load it by bit-banging the configuration, following the Renesas ForgeFPGA Configuration Guide
 * (section 7.1, Figure 26). Works for the first load and for later loads without removing power.
 * Returns false if CONFIG never goes LOW after the reset or never goes HIGH after the bitstream.
 */
static bool fpga_configure(const uint8_t *bs, size_t len)
{
    bool ok;

    /* MISO is CONFIG: plain input, no pull-up (a pull on this pad can keep the FPGA from resetting) */
    float_in(PIN_MISO);
    /* SS, SCK, MOSI low: SS low while the FPGA leaves reset makes it a configuration target */
    out(PIN_SS, 0); out(PIN_SCK, 0); out(PIN_MOSI, 0);
    /* reset: PWR low, 20 ms, then EN low too, both low for 300 ms */
    out(PIN_PWR, 0);
    sleep_ms(20);
    out(PIN_EN, 0);
    sleep_ms(300);
    gpio_put(PIN_EN, 1); gpio_put(PIN_PWR, 1);

    /* the FPGA drives CONFIG LOW once it is reset and waiting */
    if (!wait_config(0, 5000)) { ok = false; goto done; }
    sleep_ms(3);
    gpio_put(PIN_SS, 1); sleep_us(3); gpio_put(PIN_SS, 0);   /* SS high 3 us, then low */
    sleep_us(25);

    for (size_t i = 0; i < len; i++)                         /* MSB first */
        for (int k = 7; k >= 0; k--) clock_bit((bs[i] >> k) & 1);

    /* keep clocking zeros until CONFIG goes HIGH (limit about 10 ms) */
    absolute_time_t t0 = get_absolute_time();
    ok = gpio_get(PIN_MISO);
    while (!ok && absolute_time_diff_us(t0, get_absolute_time()) < 10000) {
        for (int k = 0; k < 8; k++) clock_bit(0);
        ok = gpio_get(PIN_MISO);
    }
    gpio_put(PIN_SS, 1);                                     /* SS high when CONFIG is HIGH */

done:
    /* hand SCK/MOSI/MISO/SS back as plain inputs; the FPGA design owns them now */
    float_in(PIN_SCK); float_in(PIN_MOSI); float_in(PIN_MISO); float_in(PIN_SS);
    sleep_ms(1);
    return ok;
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
    if (fpga_configure(bs, len)) {
        printf("shrike loader: configured FPGA with %u bytes\n", (unsigned)len);
    } else {
        /* CONFIG never went LOW or never went HIGH: not configured, blink fast */
        printf("shrike loader: FPGA configuration FAILED (CONFIG handshake)\n");
        for (;;) { gpio_put(PIN_LED, 1); sleep_ms(100); gpio_put(PIN_LED, 0); sleep_ms(100); }
    }

    uint32_t t0 = to_ms_since_boot(get_absolute_time());
    for (;;) {  /* slow blink = done */
        gpio_put(PIN_LED, 1); sleep_ms(500);
        gpio_put(PIN_LED, 0); sleep_ms(500);
        if (reboot_secs && to_ms_since_boot(get_absolute_time()) - t0 > reboot_secs * 1000u)
            watchdog_reboot(0, 0, 0); /* back into whatever is on flash */
    }
}
