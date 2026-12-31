// Generated from uart_to_i2c_bridge.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module uart_to_i2c_bridge_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    output wire gpio4,
    input wire gpio6,
    inout wire gpio17,
    inout wire gpio18
);
    wire n_clk_en;
    wire n_o_uart_tx;
    wire n_o_uart_tx_oe;
    wire n_o_i2c_scl;
    wire n_o_i2c_scl_oe;
    wire n_o_i2c_sda;
    wire n_o_i2c_sda_oe;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio4 = n_o_uart_tx;
    assign gpio17 = n_o_i2c_scl_oe ? n_o_i2c_scl : 1'bz;
    assign gpio18 = n_o_i2c_sda_oe ? n_o_i2c_sda : 1'bz;
    top core (
        .clk({clk_W0}),
        .clk_en({n_clk_en}),
        .i_uart_rx({gpio6}),
        .o_uart_tx({n_o_uart_tx}),
        .o_uart_tx_oe({n_o_uart_tx_oe}),
        .i_i2c_sda({gpio18}),
        .i_i2c_scl({gpio17}),
        .o_i2c_scl({n_o_i2c_scl}),
        .o_i2c_scl_oe({n_o_i2c_scl_oe}),
        .o_i2c_sda({n_o_i2c_sda}),
        .o_i2c_sda_oe({n_o_i2c_sda_oe})
    );
endmodule
