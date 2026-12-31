// Generated from quadrature_decoder.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module quadrature_decoder_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio1,
    input wire gpio2,
    output wire gpio4
);
    wire n_uart_tx;
    wire n_uart_tx_en;
    wire n_clk_en;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio4 = n_uart_tx;
    top core (
        .clk({clk_W0}),
        .enc_a({gpio1}),
        .enc_b({gpio2}),
        .uart_tx({n_uart_tx}),
        .uart_tx_en({n_uart_tx_en}),
        .clk_en({n_clk_en})
    );
endmodule
