#!/usr/bin/env python3
"""Check built examples on a Shrike-lite (RP2040) running the Shrike MicroPython firmware.

    utils/open_flow/board_test.py                    all tests, on the open-source builds
    utils/open_flow/board_test.py cordic uart_sum    the named ones
    utils/open_flow/board_test.py --shipped          the bitstreams in bitstream/, to compare

Build the examples first: make -C examples/<name>/open_source

Needs mpremote, and no wiring: only examples that the RP2040 can check over its own links to the FPGA are
here. The bitstream is read from this computer, so nothing is written to the board's storage.
"""
import argparse
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

EXAMPLES = Path(__file__).resolve().parent.parent.parent / "examples"

PRELUDE = """
import shrike, time, sys
from machine import Pin, SPI, UART, I2C
# Leave GPIO0 to 3 alone until the load is done: importing shrike sets them up for its SPI.
shrike.flash('/remote/design.bin')
for n in (0, 1, 2, 3, 14, 15): Pin(n, Pin.IN)
shrike.flash = lambda *a: None
def result(good, total, note=''): print('RESULT', good, total, note)
"""

SPI_SETUP = """
rst = Pin({rst}, Pin.OUT, value=0); time.sleep_ms(20); rst.value(1); time.sleep_ms(20)
cs = Pin(1, Pin.OUT, value=1)
spi = SPI(0, baudrate=1000000, polarity=0, phase=0, sck=Pin(2), mosi=Pin(3), miso=Pin(0))
def xfer(*tx):
    rx = bytearray(len(tx)); cs.value(0); time.sleep_us(2); spi.write_readinto(bytes(tx), rx); time.sleep_us(2)
    cs.value(1); time.sleep_us(20); return rx
"""

# Tests written here, for examples whose own script needs a person at the keyboard.
TESTS = {
    # Each byte comes back in the next transfer.
    "spi_loopback_led": SPI_SETUP.format(rst=14) + """
xfer(0); good = 0
for v in range(1, 257): good += xfer(v & 255)[0] == v - 1
result(good, 256)
""",
    # Drive the eight pins and read the pads back.
    "gpio_extender_8pin": SPI_SETUP.format(rst=14) + """
xfer(0x10); xfer(0x20); good = 0
for v in range(256):
    xfer(0x30 | v & 15); xfer(0x40 | v >> 4); xfer(0); good += xfer(0)[0] == v
result(good, 256)
""",
    # The reset is on the FPGA's LED pin, so it stays at its pull-up. Pins 12 and 13 reach the RP2040.
    "gpio_extender_14pin": """
cs = Pin(1, Pin.OUT, value=1); a = Pin(15, Pin.IN); b = Pin(14, Pin.IN)
spi = SPI(0, baudrate=1000000, polarity=0, phase=0, sck=Pin(2), mosi=Pin(3), miso=Pin(0))
def xfer(*tx):
    rx = bytearray(len(tx)); cs.value(0); time.sleep_us(2); spi.write_readinto(bytes(tx), rx); time.sleep_us(2)
    cs.value(1); time.sleep_us(20); return rx
xfer(0x10, 0); xfer(0x11, 0); good = 0
for k in range(256):
    v = (k * 641 + 5) & 0x3fff
    xfer(0x20, v & 255); xfer(0x21, v >> 8)
    rx = xfer(0, 0)
    good += (rx[0] << 8 | rx[1]) == v and a.value() == v >> 12 & 1 and b.value() == v >> 13
result(good, 256)
""",
    # The example's own packet format. Every input of each function, within 6/64 of the exact value
    # (the shipped bitstream's tangent is off by up to 0.088).
    "cordic": SPI_SETUP.format(rst=14) + """
import math
good = total = 0; worst = 0
def ask(p):
    xfer(p); time.sleep_us(50); r = xfer(0)[0]; return r - 256 if r & 128 else r
for k in range(0, 51):
    for base, f in ((0, math.cos), (0x40, math.sin), (0xC0, math.tan)):
        e = abs(ask(base | k) / 64 - f(k / 64)); worst = max(worst, e); good += e <= 6 / 64; total += 1
for a in range(-4, 4):
    for b in range(-4, 4): good += ask(0x80 | (a & 7) << 3 | b & 7) == a * b; total += 1
result(good, total, 'worst error %.4f' % worst)
""",
    "uart_sum": """
rst = Pin(2, Pin.OUT, value=1); time.sleep_ms(50); rst.value(0); time.sleep_ms(50)
u = UART(0, baudrate=115200, tx=Pin(0), rx=Pin(1)); time.sleep_ms(20); good = 0
u.write(b'\\0'); time.sleep_ms(2); u.write(b'\\0'); time.sleep_ms(4); u.read()  # the first pair can be lost
for k in range(100):
    a = k * 37 & 255; b = k * 91 + 3 & 255
    u.write(bytes([a])); time.sleep_ms(2); u.write(bytes([b])); time.sleep_ms(4); r = u.read()
    good += r == bytes([a + b & 255])
result(good, 100)
""",
    # One step a second, up then down.
    "counter_4bit": """
rst = Pin(14, Pin.OUT, value=0); up = Pin(15, Pin.OUT, value=1); pins = [Pin(n, Pin.IN) for n in (2, 1, 3, 0)]
def read(): return sum(p.value() << i for i, p in enumerate(pins))
time.sleep_ms(50); rst.value(1); time.sleep_ms(500); seen = []
for k in range(12):
    seen.append(read())
    if k == 8: up.value(0)
    time.sleep_ms(1000)
want = list(range(9)) + [7, 6, 5]
result(sum(a == b for a, b in zip(seen, want)), 12, str(seen))
""",
    "i2c_led": """
rst = Pin(3, Pin.OUT, value=0); time.sleep_ms(20); rst.value(1); time.sleep_ms(20)
i = I2C(0, sda=Pin(0, Pin.PULL_UP), scl=Pin(1, Pin.PULL_UP), freq=100000); good = 0
found = i.scan()
for k in range(50):
    try: good += i.writeto(0x32, bytes([0xAA if k & 1 else 0xFF])) == 1
    except OSError: pass
result(good + (found == [0x32]), 51, 'scan %s' % found)
""",
}

# The example's own script, run as it is. It ends by itself and prints PASS and FAIL lines or a count.
OWN = {
    "vector4_cpu": "vector4_cpu.py",
    "vector8_cpu": "vector8_cpu.py",
    "stack_processor": "multiplication.py",
    "protocol_translator/i2c_to_uart_bridge": None,
    "protocol_translator/spi_to_i2c_bridge": None,
    "protocol_translator/uart_to_i2c_bridge": None,
}


def judge(name, text):
    found = re.search(r"RESULT (\d+) (\d+) ?(.*)", text)
    if found:
        return int(found[1]), int(found[2]), found[3]
    if name == "stack_processor":  # the last byte is 5 * 2
        got = re.findall(r"Received 0x(\w\w)", text)
        value = int(got[-1], 16) & 15 if got else None  # the upper bits are the empty and full flags
        return int(value == 10), 1, f"5 * 2 = {value}"
    if "[PASS]" in text or "[FAIL]" in text:
        good = text.count("[PASS]")
        return good, good + text.count("[FAIL]"), ""
    count = re.findall(r"(\d+)\s*/\s*(\d+)", text)
    if count:
        return int(count[-1][0]), int(count[-1][1]), ""
    return 0, 1, "no result: " + " ".join(text.split())[-200:]


def bitstream(name, shipped):
    folder, pattern = ("bitstream", "*.bin") if shipped else ("open_source/build", "*_open.bin")
    found = sorted((EXAMPLES / name / folder).glob(pattern))
    return found[0] if found else None


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("names", nargs="*")
    parser.add_argument("--shipped", action="store_true", help="test the bitstreams in bitstream/")
    parser.add_argument("--port", default="auto")
    parser.add_argument("--mpremote", default=shutil.which("mpremote") or "mpremote")
    parser.add_argument("-v", "--verbose", action="store_true")
    args = parser.parse_args()
    known = [*TESTS, *OWN]
    if set(args.names) - set(known):
        sys.exit(f"no test for {', '.join(sorted(set(args.names) - set(known)))}; there are: {', '.join(known)}")
    bad = 0
    for name in args.names or known:
        image = bitstream(name, args.shipped)
        if not image:
            print(f"{name:42} skipped, no bitstream")
            continue
        code = TESTS.get(name)
        if not code:
            scripts = EXAMPLES / name / "firmware/micropython"
            code = (scripts / OWN[name] if OWN[name] else sorted(scripts.glob("*.py"))[0]).read_text()
        with tempfile.TemporaryDirectory() as folder:
            shutil.copy(image, Path(folder) / "design.bin")
            script = Path(folder) / "test.py"
            script.write_text(PRELUDE + code)
            try:
                run = subprocess.run([args.mpremote, "connect", args.port, "mount", folder, "run", str(script)],
                                     text=True, capture_output=True, timeout=90)
                text = run.stdout + run.stderr
            except subprocess.TimeoutExpired as error:
                text = "timeout " + (error.stdout or b"").decode(errors="replace")
        good, total, note = judge(name, text)
        bad += good != total
        print(f"{name:42} {'PASS' if good == total else 'FAIL'} {good}/{total} {note}", flush=True)
        if args.verbose or good != total:
            print("    " + "\n    ".join(text.strip().splitlines()[-12:]))
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
