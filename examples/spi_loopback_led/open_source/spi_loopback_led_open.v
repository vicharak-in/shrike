// Generated from spi_loopback_led.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module spi_loopback_led_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio3,
    input wire gpio4,
    input wire gpio5,
    inout wire gpio6,
    output wire gpio16,
    input wire gpio18
);
    wire n_clk_en;
    wire n_spi_miso;
    wire n_spi_miso_en;
    wire n_led;
    wire n_led_en;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio6 = n_spi_miso_en ? n_spi_miso : 1'bz;
    assign gpio16 = n_led;
    top core (
        .clk({clk_W0}),
        .clk_en({n_clk_en}),
        .rst_n({gpio18}),
        .spi_ss_n({gpio4}),
        .spi_sck({gpio3}),
        .spi_mosi({gpio5}),
        .spi_miso({n_spi_miso}),
        .spi_miso_en({n_spi_miso_en}),
        .led({n_led}),
        .led_en({n_led_en})
    );
endmodule
