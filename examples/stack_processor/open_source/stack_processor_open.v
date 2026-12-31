// Generated from stack_processor.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module stack_processor_open (
    output wire BRAM_N_WCLK,
    output wire BRAM_N_RCLK,
    input wire clk_W0,
    output wire OSC_CTRL_EN,
    output wire BRAM0_NWEN,
    output wire BRAM0_NWCLKEN,
    output wire BRAM0_NREN,
    output wire BRAM0_NRCLKEN,
    output wire BRAM0_RATIO_0,
    output wire BRAM0_RATIO_1,
    output wire BRAM0_WDATA_7,
    output wire BRAM0_WDATA_6,
    output wire BRAM0_WDATA_5,
    output wire BRAM0_WDATA_4,
    input wire BRAM0_RDATA_3,
    input wire BRAM0_RDATA_2,
    output wire BRAM0_WDATA_3,
    output wire BRAM0_WDATA_2,
    input wire BRAM0_RDATA_1,
    input wire BRAM0_RDATA_0,
    output wire BRAM0_WDATA_1,
    output wire BRAM0_WDATA_0,
    output wire BRAM0_WADDR_8,
    output wire BRAM0_WADDR_7,
    output wire BRAM0_WADDR_6,
    output wire BRAM0_WADDR_5,
    output wire BRAM0_WADDR_4,
    output wire BRAM0_WADDR_3,
    output wire BRAM0_WADDR_2,
    output wire BRAM0_WADDR_1,
    output wire BRAM0_WADDR_0,
    output wire BRAM0_RADDR_8,
    output wire BRAM0_RADDR_7,
    output wire BRAM0_RADDR_6,
    output wire BRAM0_RADDR_5,
    output wire BRAM0_RADDR_4,
    output wire BRAM0_RADDR_3,
    output wire BRAM0_RADDR_2,
    output wire BRAM0_RADDR_1,
    output wire BRAM0_RADDR_0,
    input wire gpio3,
    input wire gpio4,
    input wire gpio5,
    inout wire gpio6,
    input wire gpio18
);
    wire n_clk_en;
    wire n_spi_miso;
    wire n_spi_miso_en;
    wire n_BRAM0_RATIO_0_;
    wire n_BRAM0_RATIO_1_;
    wire n_BRAM0_DATA_IN_0_;
    wire n_BRAM0_DATA_IN_1_;
    wire n_BRAM0_DATA_IN_2_;
    wire n_BRAM0_DATA_IN_3_;
    wire n_BRAM0_DATA_IN_4_;
    wire n_BRAM0_DATA_IN_5_;
    wire n_BRAM0_DATA_IN_6_;
    wire n_BRAM0_DATA_IN_7_;
    wire n_BRAM0_WEN;
    wire n_BRAM0_WCLKEN;
    wire n_BRAM0_WRITE_ADDR_0_;
    wire n_BRAM0_WRITE_ADDR_1_;
    wire n_BRAM0_WRITE_ADDR_2_;
    wire n_BRAM0_WRITE_ADDR_3_;
    wire n_BRAM0_WRITE_ADDR_4_;
    wire n_BRAM0_WRITE_ADDR_5_;
    wire n_BRAM0_WRITE_ADDR_6_;
    wire n_BRAM0_WRITE_ADDR_7_;
    wire n_BRAM0_WRITE_ADDR_8_;
    wire n_BRAM0_REN;
    wire n_BRAM0_RCLKEN;
    wire n_BRAM0_READ_ADDR_0_;
    wire n_BRAM0_READ_ADDR_1_;
    wire n_BRAM0_READ_ADDR_2_;
    wire n_BRAM0_READ_ADDR_3_;
    wire n_BRAM0_READ_ADDR_4_;
    wire n_BRAM0_READ_ADDR_5_;
    wire n_BRAM0_READ_ADDR_6_;
    wire n_BRAM0_READ_ADDR_7_;
    wire n_BRAM0_READ_ADDR_8_;
    assign OSC_CTRL_EN = n_clk_en;
    assign BRAM0_NWEN = n_BRAM0_WEN;
    assign BRAM0_NWCLKEN = n_BRAM0_WCLKEN;
    assign BRAM0_NREN = n_BRAM0_REN;
    assign BRAM0_NRCLKEN = n_BRAM0_RCLKEN;
    assign BRAM0_RATIO_0 = n_BRAM0_RATIO_0_;
    assign BRAM0_RATIO_1 = n_BRAM0_RATIO_1_;
    assign BRAM0_WDATA_7 = n_BRAM0_DATA_IN_7_;
    assign BRAM0_WDATA_6 = n_BRAM0_DATA_IN_6_;
    assign BRAM0_WDATA_5 = n_BRAM0_DATA_IN_5_;
    assign BRAM0_WDATA_4 = n_BRAM0_DATA_IN_4_;
    assign BRAM0_WDATA_3 = n_BRAM0_DATA_IN_3_;
    assign BRAM0_WDATA_2 = n_BRAM0_DATA_IN_2_;
    assign BRAM0_WDATA_1 = n_BRAM0_DATA_IN_1_;
    assign BRAM0_WDATA_0 = n_BRAM0_DATA_IN_0_;
    assign BRAM0_WADDR_8 = n_BRAM0_WRITE_ADDR_8_;
    assign BRAM0_WADDR_7 = n_BRAM0_WRITE_ADDR_7_;
    assign BRAM0_WADDR_6 = n_BRAM0_WRITE_ADDR_6_;
    assign BRAM0_WADDR_5 = n_BRAM0_WRITE_ADDR_5_;
    assign BRAM0_WADDR_4 = n_BRAM0_WRITE_ADDR_4_;
    assign BRAM0_WADDR_3 = n_BRAM0_WRITE_ADDR_3_;
    assign BRAM0_WADDR_2 = n_BRAM0_WRITE_ADDR_2_;
    assign BRAM0_WADDR_1 = n_BRAM0_WRITE_ADDR_1_;
    assign BRAM0_WADDR_0 = n_BRAM0_WRITE_ADDR_0_;
    assign BRAM0_RADDR_8 = n_BRAM0_READ_ADDR_8_;
    assign BRAM0_RADDR_7 = n_BRAM0_READ_ADDR_7_;
    assign BRAM0_RADDR_6 = n_BRAM0_READ_ADDR_6_;
    assign BRAM0_RADDR_5 = n_BRAM0_READ_ADDR_5_;
    assign BRAM0_RADDR_4 = n_BRAM0_READ_ADDR_4_;
    assign BRAM0_RADDR_3 = n_BRAM0_READ_ADDR_3_;
    assign BRAM0_RADDR_2 = n_BRAM0_READ_ADDR_2_;
    assign BRAM0_RADDR_1 = n_BRAM0_READ_ADDR_1_;
    assign BRAM0_RADDR_0 = n_BRAM0_READ_ADDR_0_;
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
        .spi_miso_en({n_spi_miso_en}),
        .BRAM0_RATIO({n_BRAM0_RATIO_1_, n_BRAM0_RATIO_0_}),
        .BRAM0_DATA_IN({n_BRAM0_DATA_IN_7_, n_BRAM0_DATA_IN_6_, n_BRAM0_DATA_IN_5_, n_BRAM0_DATA_IN_4_, n_BRAM0_DATA_IN_3_, n_BRAM0_DATA_IN_2_, n_BRAM0_DATA_IN_1_, n_BRAM0_DATA_IN_0_}),
        .BRAM0_WEN({n_BRAM0_WEN}),
        .BRAM0_WCLKEN({n_BRAM0_WCLKEN}),
        .BRAM0_WRITE_ADDR({n_BRAM0_WRITE_ADDR_8_, n_BRAM0_WRITE_ADDR_7_, n_BRAM0_WRITE_ADDR_6_, n_BRAM0_WRITE_ADDR_5_, n_BRAM0_WRITE_ADDR_4_, n_BRAM0_WRITE_ADDR_3_, n_BRAM0_WRITE_ADDR_2_, n_BRAM0_WRITE_ADDR_1_, n_BRAM0_WRITE_ADDR_0_}),
        .BRAM0_DATA_OUT({BRAM0_RDATA_3, BRAM0_RDATA_2, BRAM0_RDATA_1, BRAM0_RDATA_0}),
        .BRAM0_REN({n_BRAM0_REN}),
        .BRAM0_RCLKEN({n_BRAM0_RCLKEN}),
        .BRAM0_READ_ADDR({n_BRAM0_READ_ADDR_8_, n_BRAM0_READ_ADDR_7_, n_BRAM0_READ_ADDR_6_, n_BRAM0_READ_ADDR_5_, n_BRAM0_READ_ADDR_4_, n_BRAM0_READ_ADDR_3_, n_BRAM0_READ_ADDR_2_, n_BRAM0_READ_ADDR_1_, n_BRAM0_READ_ADDR_0_})
    );
endmodule
