// Generated from button_debouncer.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module button_debouncer_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio0,
    output wire gpio1
);
    wire n_o_pulse;
    wire n_clk_en;
    wire n_o_pulse_en;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio1 = n_o_pulse;
    top core (
        .clk({clk_W0}),
        .i_pulse({gpio0}),
        .o_pulse({n_o_pulse}),
        .clk_en({n_clk_en}),
        .o_pulse_en({n_o_pulse_en})
    );
endmodule
