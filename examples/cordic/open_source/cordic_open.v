// Generated from cordic.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module cordic_open (
    output wire BRAM_N_WCLK,
    output wire BRAM_N_RCLK,
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio3,
    input wire gpio4,
    input wire gpio5,
    inout wire gpio6,
    input wire gpio18
);
    wire n_clk_en;
    wire n_spi_miso;
    wire n_spi_miso_en;
    assign OSC_CTRL_EN = n_clk_en;
    assign BRAM_N_WCLK = clk_W0;
    assign BRAM_N_RCLK = clk_W0;
    assign gpio6 = n_spi_miso_en ? n_spi_miso : 1'bz;
    top core (
        .clk({clk_W0}),
        .clk_en({n_clk_en}),
        .rst_n({gpio18}),
        .spi_ss_n({gpio4}),
        .spi_sck({gpio3}),
        .spi_mosi({gpio5}),
        .spi_miso({n_spi_miso}),
        .spi_miso_en({n_spi_miso_en})
    );
endmodule
