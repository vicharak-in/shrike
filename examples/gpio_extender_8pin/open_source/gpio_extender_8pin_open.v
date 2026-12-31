// Generated from gpio_extender_8pin.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module gpio_extender_8pin_open (
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    input wire gpio3,
    input wire gpio4,
    input wire gpio5,
    inout wire gpio6,
    inout wire gpio7,
    inout wire gpio8,
    inout wire gpio9,
    inout wire gpio10,
    inout wire gpio11,
    inout wire gpio12,
    inout wire gpio13,
    inout wire gpio14,
    input wire gpio18
);
    wire n_clk_en;
    wire n_spi_miso;
    wire n_spi_miso_en;
    wire n_o_gpio_pins_0_;
    wire n_o_gpio_pins_1_;
    wire n_o_gpio_pins_2_;
    wire n_o_gpio_pins_3_;
    wire n_o_gpio_pins_4_;
    wire n_o_gpio_pins_5_;
    wire n_o_gpio_pins_6_;
    wire n_o_gpio_pins_7_;
    wire n_o_gpio_en_0_;
    wire n_o_gpio_en_1_;
    wire n_o_gpio_en_2_;
    wire n_o_gpio_en_3_;
    wire n_o_gpio_en_4_;
    wire n_o_gpio_en_5_;
    wire n_o_gpio_en_6_;
    wire n_o_gpio_en_7_;
    assign OSC_CTRL_EN = n_clk_en;
    assign gpio6 = n_spi_miso_en ? n_spi_miso : 1'bz;
    assign gpio7 = n_o_gpio_en_0_ ? n_o_gpio_pins_0_ : 1'bz;
    assign gpio8 = n_o_gpio_en_1_ ? n_o_gpio_pins_1_ : 1'bz;
    assign gpio9 = n_o_gpio_en_2_ ? n_o_gpio_pins_2_ : 1'bz;
    assign gpio10 = n_o_gpio_en_3_ ? n_o_gpio_pins_3_ : 1'bz;
    assign gpio11 = n_o_gpio_en_4_ ? n_o_gpio_pins_4_ : 1'bz;
    assign gpio12 = n_o_gpio_en_5_ ? n_o_gpio_pins_5_ : 1'bz;
    assign gpio13 = n_o_gpio_en_6_ ? n_o_gpio_pins_6_ : 1'bz;
    assign gpio14 = n_o_gpio_en_7_ ? n_o_gpio_pins_7_ : 1'bz;
    top core (
        .clk({clk_W0}),
        .clk_en({n_clk_en}),
        .rst_n({gpio18}),
        .spi_ss_n({gpio4}),
        .spi_sck({gpio3}),
        .spi_mosi({gpio5}),
        .spi_miso({n_spi_miso}),
        .spi_miso_en({n_spi_miso_en}),
        .i_gpio_pins({gpio14, gpio13, gpio12, gpio11, gpio10, gpio9, gpio8, gpio7}),
        .o_gpio_pins({n_o_gpio_pins_7_, n_o_gpio_pins_6_, n_o_gpio_pins_5_, n_o_gpio_pins_4_, n_o_gpio_pins_3_, n_o_gpio_pins_2_, n_o_gpio_pins_1_, n_o_gpio_pins_0_}),
        .o_gpio_en({n_o_gpio_en_7_, n_o_gpio_en_6_, n_o_gpio_en_5_, n_o_gpio_en_4_, n_o_gpio_en_3_, n_o_gpio_en_2_, n_o_gpio_en_1_, n_o_gpio_en_0_})
    );
endmodule
