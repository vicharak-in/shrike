#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
"""Load an FPGA bitstream on a Shrike Lite through a RAM-only RP2040 loader.

usage: shrike_lite_load.py BITSTREAM.bin [--loader build/shrike_fpga_loader_ram.bin]
                           [--reboot-secs N] [--picotool PATH] [--no-reboot-to-bootsel]

Patches the bitstream into the no_flash loader image, then (picotool needed):
  picotool reboot -u -f                      (running firmware -> BOOTSEL, needs the Pico reset interface)
  picotool load -x -t bin <patched> -o 0x20000000   (write to SRAM and run it)
Flash is never written. With --reboot-secs N the loader reboots the RP2040
into whatever is on flash after N seconds (default 0 = stay in the loader).
"""
import argparse, struct, subprocess, sys, tempfile, time, os

MAGIC = b"SHRK"
BS_MAX = 65536


def patch(image: bytes, bs: bytes, secs: int) -> bytes:
    off = image.find(MAGIC + b"\0" * 8)  # magic, reboot_secs=0, len=0
    if off < 0:
        sys.exit("loader image has no empty bitstream slot (wrong file?)")
    if len(bs) == 0 or len(bs) > BS_MAX:
        sys.exit(f"bitstream size {len(bs)} outside 1..{BS_MAX}")
    img = bytearray(image)
    img[off + 4:off + 12] = struct.pack("<II", secs, len(bs))
    img[off + 12:off + 12 + len(bs)] = bs
    return bytes(img)


def run(cmd):
    print("+", " ".join(cmd))
    return subprocess.run(cmd).returncode


def main():
    here = os.path.dirname(os.path.abspath(__file__))
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("bitstream")
    ap.add_argument("--loader", default=os.path.join(here, "build", "shrike_fpga_loader_ram.bin"))
    ap.add_argument("--reboot-secs", type=int, default=0)
    ap.add_argument("--picotool", default="picotool")
    ap.add_argument("--no-reboot-to-bootsel", action="store_true",
                    help="board is already in BOOTSEL (BOOT held at power-up)")
    a = ap.parse_args()

    image = open(a.loader, "rb").read()
    bs = open(a.bitstream, "rb").read()
    patched = patch(image, bs, a.reboot_secs)

    if not a.no_reboot_to_bootsel:
        if run([a.picotool, "reboot", "-u", "-f"]) != 0:
            sys.exit("picotool reboot failed (firmware without reset interface? hold BOOT and replug, "
                     "then use --no-reboot-to-bootsel)")
        time.sleep(1.5)
    with tempfile.TemporaryDirectory() as d:
        p = os.path.join(d, "loader_patched.bin")
        open(p, "wb").write(patched)
        # the BOOTSEL device can take several seconds to enumerate after the reboot
        for _ in range(10):
            rc = run([a.picotool, "load", "-x", "-t", "bin", p, "-o", "0x20000000"])
            if rc == 0 or a.no_reboot_to_bootsel:
                break
            time.sleep(1.5)
    sys.exit(rc)


if __name__ == "__main__":
    main()
