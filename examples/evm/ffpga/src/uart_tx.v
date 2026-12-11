`timescale 1ns / 1ps

// ================================================================
// MODULE :UART Serial Transmitter (115200 Baud at 50 MHz)
// ================================================================

module uart_tx #(
    parameter CLKS_PER_BIT = 434 // 50,000,000 / 115,200 = 434
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       tx_start,
    input  wire [7:0] tx_byte,
    output reg        tx_serial = 1'b1,
    output reg        tx_busy   = 1'b0
);

reg [15:0] clk_cnt = 16'd0;
reg [3:0]  bit_idx = 4'd0;
reg [9:0]  shifter = 10'h3FF;

always @(posedge clk) begin
    if (rst) begin
        tx_serial <= 1'b1;
        tx_busy   <= 1'b0;
        clk_cnt   <= 16'd0;
        bit_idx   <= 4'd0;
        shifter   <= 10'h3FF;
    end else begin
        if (!tx_busy) begin
            tx_serial <= 1'b1;

            if (tx_start) begin
                shifter <= {1'b1, tx_byte, 1'b0};
                // Stop(1), Data[7:0], Start(0)
                tx_busy <= 1'b1;
                clk_cnt <= 16'd0;
                bit_idx <= 4'd0;
            end
        end else begin
            tx_serial <= shifter[bit_idx];

            if (clk_cnt >= CLKS_PER_BIT - 1) begin
                clk_cnt <= 16'd0;

                if (bit_idx == 4'd9) begin
                    tx_busy <= 1'b0;
                    bit_idx <= 4'd0;
                end else begin
                    bit_idx <= bit_idx + 4'd1;
                end
            end else begin
                clk_cnt <= clk_cnt + 16'd1;
            end
        end
    end
end

endmodule