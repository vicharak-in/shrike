(generating_your_first_bitstream)=

# Shrike FPGA Bitstream Generation Guide 

A bitstream configures the FPGA to implement your design. Shrike uses the [Renesas SLG47910 ForgeFPGA](https://www.renesas.com/en/products/slg47910).


Generating a bitstream takes three steps:

  1. Setup 
  2. Design & Synthesis 
  3. IO Mapping and Placement and Routing (PNR)

Before you begin, install the tools in the [setup guide](./tools_setup_guide.md).

In this guide, you’ll create a design that blinks an LED.

## 1. Setup

1. Launch Go Configure Software Hub and select **Forge FPGA** under **Develop**.

<div align="center">

 <img src="./images/bitstream_gen/go_config_launch.png" alt="Go Configure Software Hub" width="90%">

</div>

2. Double-click **SLG47910 (BB)**.
   To use the existing LED blink project instead, select **Open** in the bottom right and browse to the project’s `.ffpga` file.

<div align="center">

 <img src="./images/bitstream_gen/fpga_selection.png" alt="shrike" width="90%">

</div>

3. Now select the project name and project location of your choice. 

<div align="center">

 <img src="./images/bitstream_gen/project_path.png" alt="shrike" width="90%">

</div>

4. In the project settings window, select the first value in each drop-down menu.
It should look like this.

<div align="center">

 <img src="./images/bitstream_gen/project_setting.png" alt="shrike" width="90%">

</div>

5. Double-click the light blue **FPGA Core** square to open the design window.

<div align="center">

 <img src="./images/bitstream_gen/empty_main.png" alt="shrike" width="90%">

</div>

Check out this short video guide.

:::{raw} html
<div align="center">
  <video width="90%" controls>
    <source src="bitstream_gen/go_config_launch.webm" type="video/webm">
    Your browser does not support the video tag.
  </video>
</div>
:::

## 2. Design

Declare an output for the LED and another for its output-enable signal.

```
module led_blink (output led,
                  output led_en);
endmodule
```

The ForgeFPGA requires an enable signal for each output. Hold `led_en` high to keep the LED pin in output mode.

To toggle the LED about once a second, count cycles of the FPGA’s 50 MHz clock. The design below toggles the LED and clears the counter when the count reaches 50,000,000.


```
(* top *) module blink(
  (* iopad_external_pin, clkbuf_inhibit *) input clk,
  (* iopad_external_pin *) output LED,
  (* iopad_external_pin *) output LED_en,
  (* iopad_external_pin *) output clk_en
  );

  reg [31:0] counter;
  reg LED_status;

  assign LED_en = 1'b1;
  assign clk_en = 1'b1;
  
  always @ (posedge clk) begin
    counter <= counter + 1'b1;
    if (counter == 50_000_000) begin
      LED_status <= !LED_status;
      counter <= 32'b0;
    end
  end

  assign LED = LED_status;

endmodule 

```




Other LED blink designs work too. See the [Verilog Style Guide](./verilog_style_guide.md) for Shrike-specific requirements.

Copy the design above into `main.v` in the project.

<div align="center">

 <img src="./images/bitstream_gen/mainv_code.png" alt="shrike" width="90%">

</div>

Click the synthesis button in the bottom left. A green check mark indicates that synthesis succeeded.



## 3. IO Planning and PNR

Map the design signals to FPGA pins as follows.

 1. Open the IO planner from the top bar in the software.

<div align="center">

 <img src="./images/bitstream_gen/io_planner.png" alt="shrike" width="90%">

</div>

 2. Filter the clock signals using the CLK and OSC_ctrl tabs.
    Map `clk` to `OSC_CLK` and `clk_en` to `OSC_EN`.

<div align="center">

 <img src="./images/bitstream_gen/clk_io_map.png" alt="shrike" width="90%">

</div>
 

 3. Select only GPIO in the filter.
    The board’s FPGA LED connects to pin 16. Map `LED` to `GPIO16_OUT` and `LED_en` to `GPIO16_OE`.

<div align="center">

 <img src="./images/bitstream_gen/led_io_map.png" alt="shrike" width="90%">

</div>

 4. Save the settings and click **Generate Bitstream** in the bottom left. A green check mark indicates completion.

<div align="center">

 <img src="./images/bitstream_gen/bitstream_done.png" alt="shrike" width="90%">

</div>

 You’ve generated your first bitstream.



> [!NOTE]
> Copy `FPGA_bitstream_MCU.bin` from the project’s `ffpga/build/bitstream/` folder. The other files in that folder cannot program the FPGA. You may rename the file after copying it.

Follow [Getting Started](./getting_started.md) to upload the bitstream to your board.

Check out the [Verilog Style Guide](./verilog_style_guide.md) next.