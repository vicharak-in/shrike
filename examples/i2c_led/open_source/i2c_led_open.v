// Generated from i2c_led.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module i2c_led_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio4,
    input wire gpio5,
    inout wire gpio6,
    output wire gpio16
);
    wire n_o_sda;
    wire n_o_led;
    wire n_o_sda_oe;
    wire n_o_clk_en;
    wire n_o_led_en;
    assign OSC_CTRL_EN = n_o_clk_en;
    assign gpio6 = n_o_sda_oe ? n_o_sda : 1'bz;
    assign gpio16 = n_o_led;
    i2c_blink core (
        .i_clk({clk_W0}),
        .i_rst({gpio5}),
        .i_scl({gpio4}),
        .i_sda({gpio6}),
        .o_sda({n_o_sda}),
        .o_led({n_o_led}),
        .o_sda_oe({n_o_sda_oe}),
        .o_clk_en({n_o_clk_en}),
        .o_led_en({n_o_led_en})
    );
endmodule
