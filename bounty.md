## Open Bounties
1. Make a handheld LoRa communication device with Shrike-fi.
2. Make a retro pager with Shrike-fi
3. Test an example with the [open-source FPGA flow](./utils/open_flow/README.md). Details [below](#test-the-examples-with-the-open-source-flow).

### Test the examples with the open-source flow

These examples build with the open-source tools, but nobody has tested the result on a board, because they need extra
hardware or wiring. Pick any one.

| Example | You need | Check that |
|---|---|---|
| [`button_debouncer`](./examples/button_debouncer) | Push button | One press gives one clean edge on the output |
| [`pmod_led_blink`](./examples/pmod_led_blink) | 8-bit LED PMOD | All 8 LEDs blink |
| [`pmod_led_patterns`](./examples/pmod_led_patterns) | 8-bit LED PMOD | Every pattern plays correctly |
| [`pwm_4ch`](./examples/pwm_4ch) | 8-bit LED PMOD | The LEDs fade smoothly |
| [`pmod_dual_7seg`](./examples/pmod_dual_7seg) | Dual 7-segment PMOD, common anode | Both digits show the right numbers |
| [`ws2812_led`](./examples/ws2812_led) | WS2812 LED strip and its power supply | The colours and the pattern are right |
| [`quadrature_decoder`](./examples/quadrature_decoder) | Quadrature encoder | Position and direction are right. Shrike-lite or Shrike only |
| [`usb_to_spi`](./examples/usb_to_spi) | Arduino Uno and a level shifter | The bytes arrive in both directions |
| [Protocol bridges](./examples/protocol_translator) on Shrike-fi: `i2c_to_uart`, `spi_to_i2c`, `uart_to_i2c` | Two wires from FPGA GPIO17 and 18 to the ESP32-S3, and the test script ported to its pins | The example's own test passes |

To claim one:

1. Build it with `make -C examples/<name>/open_source` and load the `.bin` from `open_source/build/`.
2. Test it. If it fails, try the bitstream in `bitstream/` too, and say whether both fail.
3. Open a pull request that updates the **Open source** column in the example's README. Add your board, and a photo, video
   or serial output. A clear report of a failure counts too.

## Archived
1. Run an SLM on Shrike-fi (12M models)                                                      -- Completed by [ Riddhi Raj Ghosh](https://github.com/RiddhiRaj)
2. Port Serv-RISC to Shrike. [HERE](https://github.com/olofk/serv)                            -- Completed by [Shashvat](https://github.com/spr4bhu)
3. Port Yosys PicoRV32 (small) RISC-V to Shrike. [HERE](https://github.com/YosysHQ/picorv32)  -- Completed by [Shashvat](https://github.com/spr4bhu)
4. Make a PID based Line Follower using the FPGA + MCU co-design of Shrike. (under PR review)


Bounty - Vicharak Goodies.
