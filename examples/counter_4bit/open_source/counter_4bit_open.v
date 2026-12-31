// Generated from counter_4bit.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module counter_4bit_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    output wire gpio3,
    output wire gpio4,
    output wire gpio5,
    output wire gpio6,
    input wire gpio17,
    input wire gpio18
);
    wire n_out_oe_0_;
    wire n_out_oe_1_;
    wire n_out_oe_2_;
    wire n_out_oe_3_;
    wire n_osc_en;
    wire n_count_0_;
    wire n_count_1_;
    wire n_count_2_;
    wire n_count_3_;
    assign OSC_CTRL_EN = n_osc_en;
    assign gpio3 = n_count_0_;
    assign gpio4 = n_count_1_;
    assign gpio5 = n_count_2_;
    assign gpio6 = n_count_3_;
    counter core (
        .clk({clk_W0}),
        .nreset({gpio18}),
        .up_down({gpio17}),
        .out_oe({n_out_oe_3_, n_out_oe_2_, n_out_oe_1_, n_out_oe_0_}),
        .osc_en({n_osc_en}),
        .count({n_count_3_, n_count_2_, n_count_1_, n_count_0_})
    );
endmodule
