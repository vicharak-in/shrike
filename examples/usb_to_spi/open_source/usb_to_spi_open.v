// Generated from usb_to_spi.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module usb_to_spi_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    output wire gpio0,
    output wire gpio1,
    input wire gpio3,
    input wire gpio4,
    input wire gpio5,
    inout wire gpio6,
    output wire gpio7,
    input wire gpio8,
    output wire gpio16
);
    wire n_clk_en;
    wire n_spi_miso;
    wire n_spi_miso_en;
    wire n_m_ss_n;
    wire n_m_ss_n_en;
    wire n_m_sck;
    wire n_m_sck_en;
    wire n_m_mosi;
    wire n_m_mosi_en;
    wire n_led;
    wire n_led_en;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio0 = n_m_sck;
    assign gpio1 = n_m_mosi;
    assign gpio6 = n_spi_miso_en ? n_spi_miso : 1'bz;
    assign gpio7 = n_m_ss_n;
    assign gpio16 = n_led;
    top core (
        .clk({clk_W0}),
        .clk_en({n_clk_en}),
        .spi_ss_n({gpio4}),
        .spi_sck({gpio3}),
        .spi_mosi({gpio5}),
        .spi_miso({n_spi_miso}),
        .spi_miso_en({n_spi_miso_en}),
        .m_ss_n({n_m_ss_n}),
        .m_ss_n_en({n_m_ss_n_en}),
        .m_sck({n_m_sck}),
        .m_sck_en({n_m_sck_en}),
        .m_mosi({n_m_mosi}),
        .m_mosi_en({n_m_mosi_en}),
        .m_miso({gpio8}),
        .led({n_led}),
        .led_en({n_led_en})
    );
endmodule
