from machine import UART, Pin
import sys
import time

# Platform config: UART id and FPGA link pins for each board family.
# "esp32" = Shrike-fi (ESP32-S3), "rp2" = Shrike-Lite (RP2040) / Shrike (RP2350)
PLATFORM_CONFIG = {
    "esp32": {"uart_id": 1, "tx": 13, "rx": None},
    "rp2": {"uart_id": 0, "tx": 0, "rx": 1},
}

if sys.platform not in PLATFORM_CONFIG:
    raise RuntimeError("Unsupported platform: " + sys.platform)

config = PLATFORM_CONFIG[sys.platform]
uart_pins = {"tx": Pin(config["tx"])}
if config["rx"] is not None:
    uart_pins["rx"] = Pin(config["rx"])

uart = UART(config["uart_id"], baudrate=115200, **uart_pins)
def send_value(value):
    # Send raw byte over UART
    uart.write(bytes([value]))
    
    # Print info
    #print("Sent (hex): 0x{:02X}".format(value))
    #print("Sent (bin): {:08b}".format(value))
    bits = [(value >> i) & 1 for i in range(7, -1, -1)]
    #print("Bits sent:", bits)

while True:
    cmd = input("Type 'on' or 'off': ").strip().lower()
    
    if cmd == "on":
        send_value(0xAB)
        print ("LED on")
    elif cmd == "off":
        send_value(0xFF)
        print ("LED off")
    else:
        print("Invalid input, type 'on' or 'off'")
    
    time.sleep(0.2)


