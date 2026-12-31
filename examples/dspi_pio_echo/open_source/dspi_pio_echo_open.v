// Generated from dspi_pio_echo.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module dspi_pio_echo_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio3,
    inout wire gpio4,
    output wire gpio16,
    inout wire gpio17,
    inout wire gpio18
);
    wire n_clk_en;
    wire n_spi_ss_out;
    wire n_spi_ss_oe;
    wire n_dual_tx_0_;
    wire n_dual_tx_1_;
    wire n_dual_oe_0_;
    wire n_dual_oe_1_;
    wire n_led;
    wire n_led_en;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio4 = n_spi_ss_oe ? n_spi_ss_out : 1'bz;
    assign gpio16 = n_led;
    assign gpio17 = n_dual_oe_1_ ? n_dual_tx_1_ : 1'bz;
    assign gpio18 = n_dual_oe_0_ ? n_dual_tx_0_ : 1'bz;
    top core (
        .clk({clk_W0}),
        .clk_en({n_clk_en}),
        .spi_sck({gpio3}),
        .spi_ss_in({gpio4}),
        .spi_ss_out({n_spi_ss_out}),
        .spi_ss_oe({n_spi_ss_oe}),
        .dual_rx({gpio17, gpio18}),
        .dual_tx({n_dual_tx_1_, n_dual_tx_0_}),
        .dual_oe({n_dual_oe_1_, n_dual_oe_0_}),
        .led({n_led}),
        .led_en({n_led_en})
    );
endmodule
