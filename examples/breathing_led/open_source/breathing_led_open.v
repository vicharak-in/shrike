// Generated from breathing_led.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module breathing_led_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    output wire gpio16
);
    wire n_out;
    wire n_out_en;
    wire n_clk_en;
    assign OSC_CTRL_EN = n_clk_en;
    reg [3:0] reset_count = 4'd0;
    wire reset_n = &reset_count;
    always @(posedge clk_W0) if (!reset_n) reset_count <= reset_count + 4'd1;
    assign gpio16 = n_out;
    macrocellmode_autogen core (
        .clock({clk_W0}),
        .rst({reset_n}),
        .out({n_out}),
        .out_en({n_out_en}),
        .clk_en({n_clk_en})
    );
endmodule
