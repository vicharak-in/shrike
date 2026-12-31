// Generated from pwm_4ch.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module pwm_4ch_open (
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
    wire n_led_0;
    wire n_led0_oe;
    wire n_led_1;
    wire n_led1_oe;
    wire n_led_2;
    wire n_led2_oe;
    wire n_led_3;
    wire n_led3_oe;
    wire n_led_4;
    wire n_led4_oe;
    wire n_led_5;
    wire n_led5_oe;
    wire n_led_6;
    wire n_led6_oe;
    wire n_led_7;
    wire n_led7_oe;
    assign OSC_CTRL_EN = n_osc_en;
    reg [3:0] reset_count = 4'd0;
    wire reset_n = &reset_count;
    always @(posedge clk_W0) if (!reset_n) reset_count <= reset_count + 4'd1;
    assign gpio8 = n_led_7;
    assign gpio9 = n_led_6;
    assign gpio10 = n_led_0;
    assign gpio11 = n_led_1;
    assign gpio12 = n_led_2;
    assign gpio13 = n_led_3;
    assign gpio14 = n_led_4;
    assign gpio15 = n_led_5;
    DemoSequentialBreathing core (
        .nreset({reset_n}),
        .clk({clk_W0}),
        .osc_en({n_osc_en}),
        .led_0({n_led_0}),
        .led0_oe({n_led0_oe}),
        .led_1({n_led_1}),
        .led1_oe({n_led1_oe}),
        .led_2({n_led_2}),
        .led2_oe({n_led2_oe}),
        .led_3({n_led_3}),
        .led3_oe({n_led3_oe}),
        .led_4({n_led_4}),
        .led4_oe({n_led4_oe}),
        .led_5({n_led_5}),
        .led5_oe({n_led5_oe}),
        .led_6({n_led_6}),
        .led6_oe({n_led6_oe}),
        .led_7({n_led_7}),
        .led7_oe({n_led7_oe})
    );
endmodule
