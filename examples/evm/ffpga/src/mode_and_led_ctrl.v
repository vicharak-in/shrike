`timescale 1ns / 1ps

// =============================================================
// MODULE: Reset Synchronizer, Mode Toggle & LED Controller
// =============================================================

module mode_and_led_ctrl #(
    parameter CLK_FREQ = 50_000_000
)(
    input  wire clk,
    input  wire rst,
    input  wire mode_pulse,
    output reg  rst_sync     = 1'b0,
    output reg  current_mode = 1'b0,
    output wire mode_led
);

// Synchronize external Reset button (F7) to 50 MHz clock
reg rst_s0 = 1'b0;

always @(posedge clk) begin
    rst_s0   <= rst;
    rst_sync <= rst_s0;
end

// 1 Hz Heartbeat Blink in Voting Mode, Solid ON in Result Mode
reg [25:0] blink_cnt = 26'd0;
reg        blink_led = 1'b0;

always @(posedge clk) begin
    if (rst_sync) begin
        blink_cnt <= 26'd0;
        blink_led <= 1'b0;
    end else if (blink_cnt >= (CLK_FREQ / 2) - 1) begin
        blink_cnt <= 26'd0;
        blink_led <= ~blink_led;
    end else begin
        blink_cnt <= blink_cnt + 26'd1;
    end
end

// Toggle between Voting Mode (0) and Result Mode (1)
always @(posedge clk) begin
    if (rst_sync)
        current_mode <= 1'b0;
    else if (mode_pulse)
        current_mode <= ~current_mode;
end

// LED Blinks (1 Hz) in Voting Mode (0), and stays SOLID ON in Result Mode (1)
assign mode_led = (current_mode == 1'b1) ? 1'b1 : blink_led;

endmodule