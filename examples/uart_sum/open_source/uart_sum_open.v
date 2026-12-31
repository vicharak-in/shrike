// Generated from uart_sum.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module uart_sum_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio3,
    output wire gpio4,
    input wire gpio6
);
    wire n_clk_en;
    wire n_tx;
    wire n_tx_en;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio4 = n_tx;
    top core (
        .clk({clk_W0}),
        .clk_en({n_clk_en}),
        .rst({gpio3}),
        .rx({gpio6}),
        .tx({n_tx}),
        .tx_en({n_tx_en})
    );
endmodule
