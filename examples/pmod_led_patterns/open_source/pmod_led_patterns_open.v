// Generated from pmod_led_patterns.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module pmod_led_patterns_open (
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
    wire n_led_pmod_0_;
    wire n_led_pmod_1_;
    wire n_led_pmod_2_;
    wire n_led_pmod_3_;
    wire n_led_pmod_4_;
    wire n_led_pmod_5_;
    wire n_led_pmod_6_;
    wire n_led_pmod_7_;
    wire n_clk_en;
    wire n_led_en_0_;
    wire n_led_en_1_;
    wire n_led_en_2_;
    wire n_led_en_3_;
    wire n_led_en_4_;
    wire n_led_en_5_;
    wire n_led_en_6_;
    wire n_led_en_7_;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio8 = n_led_pmod_0_;
    assign gpio9 = n_led_pmod_1_;
    assign gpio10 = n_led_pmod_2_;
    assign gpio11 = n_led_pmod_3_;
    assign gpio12 = n_led_pmod_4_;
    assign gpio13 = n_led_pmod_5_;
    assign gpio14 = n_led_pmod_6_;
    assign gpio15 = n_led_pmod_7_;
    pmod_led core (
        .clk({clk_W0}),
        .led_pmod({n_led_pmod_7_, n_led_pmod_6_, n_led_pmod_5_, n_led_pmod_4_, n_led_pmod_3_, n_led_pmod_2_, n_led_pmod_1_, n_led_pmod_0_}),
        .clk_en({n_clk_en}),
        .led_en({n_led_en_7_, n_led_en_6_, n_led_en_5_, n_led_en_4_, n_led_en_3_, n_led_en_2_, n_led_en_1_, n_led_en_0_})
    );
endmodule
