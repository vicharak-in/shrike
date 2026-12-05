# Comparing Fibonacci runtimes on the RP2040 and SLG47910 FPGA

This benchmark calculates the first 100 elements of the Fibonacci sequence on each device. The computation is sequential and runs for 100 iterations.

The [archived Fibonacci project](https://github.com/vicharak-in/shrike/tree/794a7d25827e05db31fe0e50e0069f86ef372e7a/Projects/fibonaci_fpga) shows the last version before its removal in October 2025.

The test has two implementations:

1. A MicroPython program for the RP2040.
2. An FPGA design for the SLG47910 ForgeFPGA.


## Runtime comparison
   | Platform    | Time Taken |  Frequency |
   | ----------- | -----------| -----------|
   | RP2040      | 1241 us    | 125 MHz     |
   | FPGA        | 3.7 us     | 50 MHz     |


## Logic analyzer output for the FPGA

![FPGA timing trace](images/fibonacci_timing.png)

## Terminal output for the RP2040

 ![alt text](images/image.png)
