// Generated from morse_blink.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module morse_blink_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio6,
    output wire gpio16
);
    wire n_LED;
    wire n_LED_en;
    wire n_clk_en;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio16 = n_LED;
    blink core (
        .clk({clk_W0}),
        .rx({gpio6}),
        .LED({n_LED}),
        .LED_en({n_LED_en}),
        .clk_en({n_clk_en})
    );
endmodule
