#!/usr/bin/env python3
"""Add the open-source flow to an example that has a Go Configure project.

    utils/open_flow/convert.py led_blink                     one example
    utils/open_flow/convert.py led_blink uart_sum ...        several

Reads examples/<name>/<name>.ffpga for the source list, pin map and pad settings, and writes
examples/<name>/open_source/: a wrapper, a pin file and a Makefile. The example's Verilog is not
changed. The wrapper joins each GPIO's in, out and output-enable ports into one pad.

Needs yosys on the PATH, and open-shrike next to this repository (or OPEN_SHRIKE=<folder>).
"""
import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
EXAMPLES = ROOT / "examples"
FLOW = Path(os.environ.get("OPEN_SHRIKE", ROOT.parent / "open-shrike")) / "forgefpga-flow"
PCF_CC = FLOW / "nextpnr/himbaechel/uarch/slg47910/pcf.cc"
OSC_MHZ = 50.0
# The vendor's internal active-low reset. The open flow cannot read it, so the wrapper makes one.
RESET_PAD = (31, 11, "in", 0)
PAD_CONFIG_BYTE = 28  # the pad settings start at bit 224 of the project's register data


class ConversionError(Exception):
    pass


def pin_tables():
    """The chip's pins by (row, col): GPIO numbers, and control/BRAM names by (row, col, index)."""
    text = PCF_CC.read_text()
    gpio = {(int(r), int(c)): int(n)
            for n, r, c in re.findall(r'\{"GPIO(\d+)", \{(\d+), (\d+)\}\}', text)}
    outputs = {(int(r), int(c), int(i)): name for name, r, c, i in
               re.findall(r'\{"(PLL_[A-Z0-9_]+(?:\[\d\])?)", \{(\d+), (\d+), (\d)\}\}', text)}
    outputs.pop((0, 12, 1), None)  # PLL_LOCK, an input
    for k in range(12):
        outputs[0, 12 + k // 2, k % 2] = f"PLL_CTRL_FBDIV[{k}]"
    for k in range(6):
        outputs[31, 19 + k // 2, k % 2] = f"PLL_CTRL_REFDIV[{k}]"
    inputs = {(0, 12, 1): "PLL_LOCK", (0, 25, 0): "OSC_READY"}

    table = text[text.index("north_pins["):text.index("pin_names = {")]
    pins = [tuple(map(int, p)) for p in re.findall(r"\{(\d+), (\d+), (\d)\}", table)]
    if len(gpio) != 19 or len(pins) != 160:
        raise SystemExit(f"{PCF_CC}: the pin tables have changed, update pin_tables()")
    names = ["NWEN", "NWCLKEN", "NREN", "NRCLKEN"] + [
        f"{bus}[{i}]" for bus, width in
        (("RATIO", 2), ("WDATA", 8), ("WADDR", 9), ("RADDR", 9), ("RDATA", 8)) for i in range(width)]
    for ram in range(8):
        for name, (row, col, index) in zip(names, pins[40 * (ram % 4):]):
            col = col if ram < 4 else 31 - col
            (inputs if "RDATA" in name else outputs)[row, col, index] = f"BRAM{ram}_{name}"
    return gpio, outputs, inputs


def read_project(path):
    text = path.read_text(errors="replace")
    modules = re.search(r"<modules>(.*?)</modules>", text, re.S)[1]
    sources = []
    for section in ("scr", "lib"):
        block = re.search(rf"<{section}>(.*?)</{section}>", modules, re.S)
        for name in re.findall(r'filename="([^"]+)"', block[1] if block else ""):
            found = [p for d in ("src", "lib", "") if (p := path.parent / "ffpga" / d / name).is_file()]
            if not found:
                raise ConversionError(f"source {name} not found")
            sources.append(found[0])
    records = re.findall(r'<record id="([^"]+)">\s*<port-name>([^<]*)</port-name>', text)
    registers = [int(b, 16) for b in re.search(r"<nvmData[^>]*>([^<]*)", text)[1].split()]
    return sources, records, registers


def find_top(sources):
    tops = []
    for source in sources:
        code = re.sub(r"//[^\n]*|/\*.*?\*/", "", source.read_text(errors="replace"), flags=re.S)
        tops += re.findall(r"\(\*\s*top\s*\*\)\s*module\s+(\w+)", code)
    if len(tops) != 1:
        raise ConversionError(f"expected one (* top *) module, found {tops}")
    return tops[0]


def read_ports(sources, top):
    """The top module's ports from Yosys: {name: (direction, [bit names], bits)}."""
    files = " ".join(f'"{s}"' for s in sources)
    script = (f"read_verilog -sv {files}; "
              f"hierarchy -top {top}; proc; flatten; opt -full; write_json ports.json")
    with tempfile.TemporaryDirectory(dir=ROOT) as folder:  # YoWASP's Yosys cannot see the host's /tmp
        run = subprocess.run(["yosys", "-q", "-p", script], cwd=folder, text=True, capture_output=True)
        written = Path(folder) / "ports.json"
        netlist = json.loads(written.read_text()) if written.is_file() else None
    if run.returncode or not netlist:
        errors = [l for l in (run.stdout + run.stderr).splitlines() if "ERROR" in l]
        raise ConversionError(errors[0] if errors else "yosys failed")
    ports = {}
    for name, port in netlist["modules"][top]["ports"].items():
        bits, offset = port["bits"], port.get("offset", 0)
        vector = len(bits) > 1 or "offset" in port
        order = range(len(bits))
        if port.get("upto"):
            order = reversed(order)
        names = [f"{name}[{offset + i}]" if vector else name for i in order]
        ports[name] = (port["direction"], names, bits)
    return ports


def pad_options(registers, gpio):
    slot = {16: 18, 18: 16}.get(gpio, gpio)
    byte = registers[PAD_CONFIG_BYTE + slot // 2]
    bits = byte >> (4 * (slot % 2)) & 15
    pullup = ("no", "no", "1x", "2x")[bits & 3]
    options = f"-pullup {pullup}"
    if bits & 4:
        options += " -open_drain"
    if bits & 8:
        options += " -drive 2x"
    return options


def convert(project, tables):
    gpio_at, output_at, input_at = tables
    sources, records, registers = read_project(project)
    out = project.parent / "open_source"
    top = find_top(sources)
    ports = read_ports(sources, top)
    bit = {n: (direction, value) for direction, names, bits in ports.values()
           for n, value in zip(names, bits)}
    notes, decls, body, pins, mapped = [], [], [], [], set()
    drives = {}    # input bit of the design -> wrapper expression
    gpios = {}     # GPIO number -> {"in0"|"out0"|"out1": port bit}
    pll_clock, control, ram_clocks = None, {}, []

    def net(port):
        return "n_" + re.sub(r"\W", "_", port)

    absent = sorted({port for _, port in records if port not in bit})
    if absent:
        notes.append(f"the pin map also names ports the design does not have: {', '.join(absent)}")
    for record, port in records:
        if port not in bit:
            continue
        direction = bit[port][0]
        mapped.add(port)
        clock = re.fullmatch(r"CLK_t\[0:0\]_([NSW])_(in|out)(\d)", record)
        pad = re.fullmatch(r"IOB_t\[0:0\]_xy\[(\d+):(\d+)\]_(in|out)(\d)", record)
        if clock:
            side, way, index = clock.groups()
            if way == "in":
                pin = f"{side}{index}"
                decls.append(f"input wire clk_{pin}")
                pins.append(f"set_io clk_{pin} {pin}")
                drives[port] = f"clk_{pin}"
                if pin == "W1":
                    pll_clock = "clk_W1"
            else:
                pin = f"BRAM_{side}_{'WR'[int(index)]}CLK"
                decls.append(f"output wire {pin}")
                ram_clocks.append((pin, port))
                pins.append(f"set_io {pin} {pin}")
            continue
        if not pad:
            raise ConversionError(f"unknown pin record {record}")
        row, col, way, index = int(pad[1]), int(pad[2]), pad[3], int(pad[4])
        if (way == "in") != (direction == "input"):
            notes.append(f"{port} is an {direction}, but its pin record is {way}{index}")
            if direction == "output" or way == "out":
                continue
        if (row, col) in gpio_at:
            gpios.setdefault(gpio_at[row, col], {})[way + str(index)] = port
            continue
        pin = ("OSC_CTRL_EN" if (row, col, way, index) == (0, 25, "out", 0)
               else (input_at if way == "in" else output_at).get((row, col, index)))
        if (row, col, way, index) == RESET_PAD:
            drives[port] = "reset_n"
            continue
        if not pin:
            raise ConversionError(f"no pin for {record} ({port})")
        pin_port = re.sub(r"\W+", "_", pin).strip("_")
        pins.append(f"set_io {pin_port} {pin}")
        if way == "in":
            decls.append(f"input wire {pin_port}")
            drives[port] = pin_port
        else:
            decls.append(f"output wire {pin_port}")
            body.append(f"assign {pin_port} = {net(port)};")
            control[pin] = bit[port][1]

    if "reset_n" in drives.values():
        clocks = sorted({d for d in drives.values() if d.startswith("clk_")})
        if len(clocks) != 1:
            raise ConversionError("the internal reset needs a design with one clock")
        body += ["reg [3:0] reset_count = 4'd0;", "wire reset_n = &reset_count;",
                 f"always @(posedge {clocks[0]}) if (!reset_n) reset_count <= reset_count + 4'd1;"]
        notes.append("the vendor's internal reset is replaced by a 15-cycle power-on reset")

    for pin, port in ram_clocks:
        body.append(f"assign {pin} = {drives[port] if bit[port][0] == 'input' else net(port)};")

    for number, use in sorted(gpios.items()):
        pad = f"gpio{number}"
        if "out1" in use and "out0" not in use:
            notes.append(f"GPIO{number}: output enable {use['out1']} has no data port, pad driven low")
        if "out0" in use and "out1" not in use:
            notes.append(f"GPIO{number}: {use['out0']} has no output enable, pad left undriven")
        driven = "out1" in use
        decls.append(f"{'inout' if driven else 'input'} wire {pad}")
        if driven:
            data = net(use["out0"]) if "out0" in use else "1'b0"
            enable = bit[use["out1"]][1]
            body.append(f"assign {pad} = {data};" if enable == "1" and "in0" not in use
                        else f"assign {pad} = {net(use['out1'])} ? {data} : 1'bz;")
            if enable == "1" and "in0" not in use:
                decls[-1] = f"output wire {pad}"
        if "in0" in use:
            drives[use["in0"]] = pad
        pins.append(f"set_io {pad_options(registers, number)} {pad} GPIO{number}")

    connections, nets = [], []
    for port, (direction, names, _) in ports.items():
        for n in names:
            if direction == "output":
                nets.append(f"wire {net(n)};")
            elif n not in drives:
                notes.append(f"input {n} has no pin, tied to 0")
        value = [net(n) if direction == "output" else drives.get(n, "1'b0") for n in names]
        connections.append(f".{port}({{{', '.join(reversed(value))}}})")
        loose = [n for n in names if direction == "output" and n not in mapped]
        if loose:
            notes.append(f"output {', '.join(loose)} has no pin")

    frequency = OSC_MHZ
    if pll_clock:
        def field(pin, width):
            values = [control.get(f"{pin}[{i}]", "0") for i in range(width)]
            if any(v not in ("0", "1") for v in values):
                raise ConversionError(f"{pin} is not constant, so the PLL frequency is unknown")
            return sum(int(v) << i for i, v in enumerate(values))
        if control.get("PLL_CTRL_BYPASS") != "1":
            divide = (field("PLL_CTRL_REFDIV", 6) * field("PLL_CTRL_POSTDIV1", 3)
                      * field("PLL_CTRL_POSTDIV2", 3))
            if not divide:
                raise ConversionError("a PLL divider is 0")
            frequency = OSC_MHZ * field("PLL_CTRL_FBDIV", 12) / divide
        pins.append(f"set_frequency {pll_clock} {frequency:g}")

    wrapper = re.sub(r"\W", "_", project.stem) + "_open"
    made = f"Generated from {project.name} by utils/open_flow/convert.py"
    lines = [f"// {made}", "// Joins the design's in, out and output-enable ports into pads for the open-source flow.",
             f"module {wrapper} ("]
    lines += ["    " + d + ("," if i < len(decls) - 1 else "") for i, d in enumerate(decls)]
    lines += [");"] + ["    " + l for l in nets] + ["    " + l for l in body]
    lines += [f"    {top} core (", ",\n".join("        " + c for c in connections), "    );", "endmodule", ""]
    out.mkdir(exist_ok=True)
    (out / f"{wrapper}.v").write_text("\n".join(lines))
    (out / f"{wrapper}.pcf").write_text(f"# {made}\n" + "\n".join(pins) + "\n")
    listed = " \\\n          ".join(os.path.relpath(s, out) for s in sources)
    (out / "Makefile").write_text(f"SOURCES = {listed}\n\n"
                                  f"include {os.path.relpath(ROOT / 'utils/open_flow/open_flow.mk', out)}\n")
    return notes


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("names", nargs="+", help="example folders, such as led_blink or logic_gates/and")
    args = parser.parse_args()
    if not PCF_CC.is_file():
        sys.exit(f"{PCF_CC} not found: clone open-shrike with its submodules, or set OPEN_SHRIKE")
    tables, failed = pin_tables(), 0
    for name in args.names:
        projects = sorted((EXAMPLES / name).glob("*.ffpga"))
        try:
            if len(projects) != 1:
                raise ConversionError(f"expected one .ffpga project, found {len(projects)}")
            notes = convert(projects[0], tables)
            print(f"{name}: done")
            for note in notes:
                print(f"    note: {note}")
        except ConversionError as error:
            failed += 1
            print(f"{name}: {error}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
