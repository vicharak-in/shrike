// Generated from uart_led.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module uart_led_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio6,
    input wire gpio7,
    output wire gpio16
);
    wire n_led;
    wire n_clk_en;
    wire n_led_en;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio16 = n_led;
    top core (
        .rx({gpio6}),
        .rst({gpio7}),
        .clk({clk_W0}),
        .led({n_led}),
        .clk_en({n_clk_en}),
        .led_en({n_led_en})
    );
endmodule
