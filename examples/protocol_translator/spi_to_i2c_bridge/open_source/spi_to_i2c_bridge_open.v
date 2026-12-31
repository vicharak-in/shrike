// Generated from spi_to_i2c_bridge.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module spi_to_i2c_bridge_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio3,
    input wire gpio4,
    input wire gpio5,
    inout wire gpio6,
    inout wire gpio17,
    inout wire gpio18
);
    wire n_clk_en;
    wire n_o_spi_miso;
    wire n_o_spi_miso_oe;
    wire n_o_i2c_scl;
    wire n_o_i2c_scl_oe;
    wire n_o_i2c_sda;
    wire n_o_i2c_sda_oe;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio6 = n_o_spi_miso_oe ? n_o_spi_miso : 1'bz;
    assign gpio17 = n_o_i2c_scl_oe ? n_o_i2c_scl : 1'bz;
    assign gpio18 = n_o_i2c_sda_oe ? n_o_i2c_sda : 1'bz;
    top core (
        .clk({clk_W0}),
        .clk_en({n_clk_en}),
        .i_spi_sck({gpio3}),
        .i_spi_mosi({gpio5}),
        .o_spi_miso({n_o_spi_miso}),
        .o_spi_miso_oe({n_o_spi_miso_oe}),
        .i_spi_ss({gpio4}),
        .i_i2c_sda({gpio18}),
        .i_i2c_scl({gpio17}),
        .o_i2c_scl({n_o_i2c_scl}),
        .o_i2c_scl_oe({n_o_i2c_scl_oe}),
        .o_i2c_sda({n_o_i2c_sda}),
        .o_i2c_sda_oe({n_o_i2c_sda_oe})
    );
endmodule
