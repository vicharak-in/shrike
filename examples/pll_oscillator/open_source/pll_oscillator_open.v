// Generated from pll_oscillator.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module pll_oscillator_open (
    input wire clk_W1,
    output wire PLL_REF_CLK_SELECTION,
    output wire PLL_CTRL_BYPASS,
    output wire PLL_CTRL_FBDIV_0,
    output wire PLL_CTRL_FBDIV_1,
    output wire PLL_CTRL_FBDIV_2,
    output wire PLL_CTRL_FBDIV_3,
    output wire PLL_CTRL_FBDIV_4,
    output wire PLL_CTRL_FBDIV_5,
    output wire PLL_CTRL_FBDIV_6,
    output wire PLL_CTRL_FBDIV_7,
    output wire PLL_CTRL_FBDIV_8,
    output wire PLL_CTRL_FBDIV_9,
    output wire PLL_CTRL_FBDIV_10,
    output wire PLL_CTRL_FBDIV_11,
    output wire PLL_CTRL_EN,
    output wire PLL_CTRL_POSTDIV1_0,
    output wire PLL_CTRL_POSTDIV1_1,
    output wire PLL_CTRL_POSTDIV1_2,
    output wire PLL_CTRL_POSTDIV2_0,
    output wire PLL_CTRL_POSTDIV2_1,
    output wire PLL_CTRL_POSTDIV2_2,
    output wire OSC_CTRL_EN,
    output wire PLL_CTRL_REFDIV_0,
    output wire PLL_CTRL_REFDIV_1,
    output wire PLL_CTRL_REFDIV_2,
    output wire PLL_CTRL_REFDIV_3,
    output wire PLL_CTRL_REFDIV_4,
    output wire PLL_CTRL_REFDIV_5,
    input wire gpio0,
    input wire gpio1,
    output wire gpio2,
    output wire gpio7,
    output wire gpio17,
    output wire gpio18
);
    wire n_OSC_CTRL_EN;
    wire n_PLL_REF_CLK_SELECTION;
    wire n_PLL_CTRL_BYPASS;
    wire n_PLL_CTRL_EN;
    wire n_PLL_CTRL_REFDIV_0_;
    wire n_PLL_CTRL_REFDIV_1_;
    wire n_PLL_CTRL_REFDIV_2_;
    wire n_PLL_CTRL_REFDIV_3_;
    wire n_PLL_CTRL_REFDIV_4_;
    wire n_PLL_CTRL_REFDIV_5_;
    wire n_PLL_CTRL_FBDIV_0_;
    wire n_PLL_CTRL_FBDIV_1_;
    wire n_PLL_CTRL_FBDIV_2_;
    wire n_PLL_CTRL_FBDIV_3_;
    wire n_PLL_CTRL_FBDIV_4_;
    wire n_PLL_CTRL_FBDIV_5_;
    wire n_PLL_CTRL_FBDIV_6_;
    wire n_PLL_CTRL_FBDIV_7_;
    wire n_PLL_CTRL_FBDIV_8_;
    wire n_PLL_CTRL_FBDIV_9_;
    wire n_PLL_CTRL_FBDIV_10_;
    wire n_PLL_CTRL_FBDIV_11_;
    wire n_PLL_CTRL_POSTDIV1_0_;
    wire n_PLL_CTRL_POSTDIV1_1_;
    wire n_PLL_CTRL_POSTDIV1_2_;
    wire n_PLL_CTRL_POSTDIV2_0_;
    wire n_PLL_CTRL_POSTDIV2_1_;
    wire n_PLL_CTRL_POSTDIV2_2_;
    wire n_counter_0_;
    wire n_counter_1_;
    wire n_counter_2_;
    wire n_counter_3_;
    wire n_counter_oe0;
    wire n_counter_oe1;
    wire n_counter_oe2;
    wire n_counter_oe3;
    assign PLL_REF_CLK_SELECTION = n_PLL_REF_CLK_SELECTION;
    assign PLL_CTRL_BYPASS = n_PLL_CTRL_BYPASS;
    assign PLL_CTRL_FBDIV_0 = n_PLL_CTRL_FBDIV_0_;
    assign PLL_CTRL_FBDIV_1 = n_PLL_CTRL_FBDIV_1_;
    assign PLL_CTRL_FBDIV_2 = n_PLL_CTRL_FBDIV_2_;
    assign PLL_CTRL_FBDIV_3 = n_PLL_CTRL_FBDIV_3_;
    assign PLL_CTRL_FBDIV_4 = n_PLL_CTRL_FBDIV_4_;
    assign PLL_CTRL_FBDIV_5 = n_PLL_CTRL_FBDIV_5_;
    assign PLL_CTRL_FBDIV_6 = n_PLL_CTRL_FBDIV_6_;
    assign PLL_CTRL_FBDIV_7 = n_PLL_CTRL_FBDIV_7_;
    assign PLL_CTRL_FBDIV_8 = n_PLL_CTRL_FBDIV_8_;
    assign PLL_CTRL_FBDIV_9 = n_PLL_CTRL_FBDIV_9_;
    assign PLL_CTRL_FBDIV_10 = n_PLL_CTRL_FBDIV_10_;
    assign PLL_CTRL_FBDIV_11 = n_PLL_CTRL_FBDIV_11_;
    assign PLL_CTRL_EN = n_PLL_CTRL_EN;
    assign PLL_CTRL_POSTDIV1_0 = n_PLL_CTRL_POSTDIV1_0_;
    assign PLL_CTRL_POSTDIV1_1 = n_PLL_CTRL_POSTDIV1_1_;
    assign PLL_CTRL_POSTDIV1_2 = n_PLL_CTRL_POSTDIV1_2_;
    assign PLL_CTRL_POSTDIV2_0 = n_PLL_CTRL_POSTDIV2_0_;
    assign PLL_CTRL_POSTDIV2_1 = n_PLL_CTRL_POSTDIV2_1_;
    assign PLL_CTRL_POSTDIV2_2 = n_PLL_CTRL_POSTDIV2_2_;
    assign OSC_CTRL_EN = n_OSC_CTRL_EN;
    assign PLL_CTRL_REFDIV_0 = n_PLL_CTRL_REFDIV_0_;
    assign PLL_CTRL_REFDIV_1 = n_PLL_CTRL_REFDIV_1_;
    assign PLL_CTRL_REFDIV_2 = n_PLL_CTRL_REFDIV_2_;
    assign PLL_CTRL_REFDIV_3 = n_PLL_CTRL_REFDIV_3_;
    assign PLL_CTRL_REFDIV_4 = n_PLL_CTRL_REFDIV_4_;
    assign PLL_CTRL_REFDIV_5 = n_PLL_CTRL_REFDIV_5_;
    reg [3:0] reset_count = 4'd0;
    wire reset_n = &reset_count;
    always @(posedge clk_W1) if (!reset_n) reset_count <= reset_count + 4'd1;
    assign gpio2 = n_counter_1_;
    assign gpio7 = n_counter_0_;
    assign gpio17 = n_counter_3_;
    assign gpio18 = n_counter_2_;
    counter_4bit_pll core (
        .pll_clk({clk_W1}),
        .nreset({reset_n}),
        .OSC_CTRL_EN({n_OSC_CTRL_EN}),
        .sel({gpio0}),
        .byp({gpio1}),
        .PLL_REF_CLK_SELECTION({n_PLL_REF_CLK_SELECTION}),
        .PLL_CTRL_BYPASS({n_PLL_CTRL_BYPASS}),
        .PLL_CTRL_EN({n_PLL_CTRL_EN}),
        .PLL_CTRL_REFDIV({n_PLL_CTRL_REFDIV_5_, n_PLL_CTRL_REFDIV_4_, n_PLL_CTRL_REFDIV_3_, n_PLL_CTRL_REFDIV_2_, n_PLL_CTRL_REFDIV_1_, n_PLL_CTRL_REFDIV_0_}),
        .PLL_CTRL_FBDIV({n_PLL_CTRL_FBDIV_11_, n_PLL_CTRL_FBDIV_10_, n_PLL_CTRL_FBDIV_9_, n_PLL_CTRL_FBDIV_8_, n_PLL_CTRL_FBDIV_7_, n_PLL_CTRL_FBDIV_6_, n_PLL_CTRL_FBDIV_5_, n_PLL_CTRL_FBDIV_4_, n_PLL_CTRL_FBDIV_3_, n_PLL_CTRL_FBDIV_2_, n_PLL_CTRL_FBDIV_1_, n_PLL_CTRL_FBDIV_0_}),
        .PLL_CTRL_POSTDIV1({n_PLL_CTRL_POSTDIV1_2_, n_PLL_CTRL_POSTDIV1_1_, n_PLL_CTRL_POSTDIV1_0_}),
        .PLL_CTRL_POSTDIV2({n_PLL_CTRL_POSTDIV2_2_, n_PLL_CTRL_POSTDIV2_1_, n_PLL_CTRL_POSTDIV2_0_}),
        .counter({n_counter_3_, n_counter_2_, n_counter_1_, n_counter_0_}),
        .counter_oe0({n_counter_oe0}),
        .counter_oe1({n_counter_oe1}),
        .counter_oe2({n_counter_oe2}),
        .counter_oe3({n_counter_oe3})
    );
endmodule
