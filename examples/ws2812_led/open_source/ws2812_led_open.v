// Generated from ws2812_led.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module ws2812_led_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio1,
    output wire gpio8
);
    wire n_DO;
    wire n_clk_en;
    wire n_do_en;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio8 = n_DO;
    wstest core (
        .clk({clk_W0}),
        .reset({gpio1}),
        .DO({n_DO}),
        .clk_en({n_clk_en}),
        .do_en({n_do_en})
    );
endmodule
