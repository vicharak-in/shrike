(verilog_style_guide)=

# Verilog Style Guide for Shrike 

Designs for Shrike’s ForgeFPGA need the following synthesis attributes and pin settings in Renesas Go Configure Software Hub.

:::{note}

The open-source flow does not need these attributes, and it handles output enables differently: use a plain `output`, or an `inout` port for a bidirectional pin. See [Generating Your First Bitstream](./generating_your_first_bitstream.md).

:::



## Synthesis attributes 
Yosys uses these attributes to identify the top module and its external ports:

1. `(* top *)` identifies the top module for synthesis.

2. Apply `(* iopad_external_pin, clkbuf_inhibit *)` to the top-level clock input.

3. Apply `(* iopad_external_pin *)` to top-level ports that map to GPIO pins so that the I/O planner can identify them after synthesis.

The top module for this I²C example uses all three:

 ```
(* top *) module  i2c_blink #( parameter I2C_SLAVE_ADR = 7'h32
		  ) ( 
		(* iopad_external_pin, clkbuf_inhibit *) input i_clk,
		(* iopad_external_pin *) input i_rst,
		(* iopad_external_pin *) input i_scl,
		(* iopad_external_pin *) input i_sda,
		(* iopad_external_pin *) output o_sda,
		(* iopad_external_pin *) output o_led,
		  
		  // output enable signal
		(* iopad_external_pin *) output o_sda_oe,
		(* iopad_external_pin *) output o_clk_en,
		(* iopad_external_pin *) output o_led_en );
 ```


## Output Enable 

Each GPIO output on the ForgeFPGA has an output-enable signal. Drive it high when the pin is an output. For a dedicated output, you can hold it high permanently.

![alt text](./images/output.png)

Dedicated inputs default to input mode and do not need an output enable.


## INOUT 

To implement a bidirectional signal such as SDA, declare separate input, output, and output-enable signals:

```
    input i_sda;
    output o_sda;
    output o_sda_oe;
```

To drive SDA, set `o_sda_oe` high and drive the desired value on `o_sda`. To release the pin and read it, set `o_sda_oe` low and sample `i_sda`.

![alt text](./images/inout.png)


## Clock Enable

The FPGA’s internal oscillator supplies a 50 MHz clock to the logic fabric.

The top module must provide a clock-enable output. Hold it high if the design always uses the oscillator.

![alt text](./images/clk.png)




