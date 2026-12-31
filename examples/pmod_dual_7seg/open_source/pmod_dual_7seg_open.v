// Generated from pmod_dual_7seg.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module pmod_dual_7seg_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    output wire gpio8,
    output wire gpio9,
    output wire gpio10,
    output wire gpio11,
    output wire gpio12,
    output wire gpio13,
    output wire gpio14,
    output wire gpio15
);
    wire n_osc_en;
    wire n_out_a;
    wire n_out_b;
    wire n_out_c;
    wire n_out_d;
    wire n_out_e;
    wire n_out_f;
    wire n_out_g;
    wire n_active_digit;
    wire n_out_a_oe;
    wire n_out_b_oe;
    wire n_out_c_oe;
    wire n_out_d_oe;
    wire n_out_e_oe;
    wire n_out_f_oe;
    wire n_out_g_oe;
    wire n_active_digit_oe;
    assign OSC_CTRL_EN = n_osc_en;
    reg [3:0] reset_count = 4'd0;
    wire reset_n = &reset_count;
    always @(posedge clk_W0) if (!reset_n) reset_count <= reset_count + 4'd1;
    assign gpio8 = n_out_c;
    assign gpio9 = n_active_digit;
    assign gpio10 = n_out_b;
    assign gpio11 = n_out_a;
    assign gpio12 = n_out_e;
    assign gpio13 = n_out_d;
    assign gpio14 = n_out_f;
    assign gpio15 = n_out_g;
    sevenseg core (
        .nreset({reset_n}),
        .clk({clk_W0}),
        .osc_en({n_osc_en}),
        .out_a({n_out_a}),
        .out_b({n_out_b}),
        .out_c({n_out_c}),
        .out_d({n_out_d}),
        .out_e({n_out_e}),
        .out_f({n_out_f}),
        .out_g({n_out_g}),
        .active_digit({n_active_digit}),
        .out_a_oe({n_out_a_oe}),
        .out_b_oe({n_out_b_oe}),
        .out_c_oe({n_out_c_oe}),
        .out_d_oe({n_out_d_oe}),
        .out_e_oe({n_out_e_oe}),
        .out_f_oe({n_out_f_oe}),
        .out_g_oe({n_out_g_oe}),
        .active_digit_oe({n_active_digit_oe})
    );
endmodule
