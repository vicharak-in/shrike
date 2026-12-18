`timescale 1ns / 1ps

// ================================================================
// MODULE: Mechanical Button Debouncer & Single-Pulse Generator
// ================================================================

module button_debouncer #(
    parameter DEBOUNCE_LIMIT = 500_000 // 10 ms at 50 MHz clock
)(
    input  wire clk,
    input  wire rst,
    input  wire btn_in,
    output reg  btn_pulse = 1'b0
);

reg sync_0     = 1'b0;
reg sync_1     = 1'b0;
reg btn_stable = 1'b0;
reg [31:0] counter = 32'd0;

always @(posedge clk)begin
    if (rst) begin
        sync_0     <= 1'b0;
        sync_1     <= 1'b0;
        btn_stable <= 1'b0;
        counter    <= 32'd0;
        btn_pulse  <= 1'b0;
    end else begin
        sync_0    <= btn_in;
        sync_1    <= sync_0;
        btn_pulse <= 1'b0;

        if (sync_1 != btn_stable) begin
            if (counter >= DEBOUNCE_LIMIT - 1) begin
                btn_stable <= sync_1;
                counter    <= 32'd0;
                if (sync_1 == 1'b1)
                    btn_pulse <= 1'b1;
            end else begin
                    counter <= counter + 32'd1;
            end
        end else begin
            counter <= 32'd0;
        end
    end
end

endmodule