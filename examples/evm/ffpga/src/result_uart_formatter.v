`timescale 1ns / 1ps

// =============================================================
// MODULE: Result Mode UART String Formatter FSM
// =============================================================

module result_uart_formatter #(
    parameter REPORT_DELAY = 50_000_000
)(
    input  wire       clk,
    input  wire       rst_sync,
    input  wire       current_mode,
    input  wire       tx_busy,
    input  wire [7:0] ascii_hundreds,
    input  wire [7:0] ascii_tens,
    input  wire [7:0] ascii_ones,
    output reg  [1:0] cand_idx = 2'd0,
    output reg        tx_start = 1'b0,
    output reg  [7:0] tx_byte  = 8'h20
);

localparam S_LOAD  = 2'd0;
localparam S_WAIT  = 2'd1;
localparam S_PAUSE = 2'd2;
localparam [1:0] LAST_CAND = 2'd3;

reg [1:0]  state     = S_LOAD;
reg [2:0]  char_idx  = 3'd0;
reg [31:0] delay_cnt = 32'd0;

always @(posedge clk) begin
    if (rst_sync || (current_mode == 1'b0)) begin
        state     <= S_LOAD;
        cand_idx  <= 2'd0;
        char_idx  <= 3'd0;
        delay_cnt <= 32'd0;
        tx_start  <= 1'b0;
        tx_byte   <= 8'h20;
    end else begin
        case (state)
            S_LOAD: begin
                if (!tx_busy) begin
                    case (char_idx)
                        3'd0: tx_byte <= "C";
                        3'd1: tx_byte <= 8'h31 + {6'd0, cand_idx};
                        3'd2: tx_byte <= ":";
                        3'd3: tx_byte <= ascii_hundreds;
                        3'd4: tx_byte <= ascii_tens;
                        3'd5: tx_byte <= ascii_ones;
                        3'd6: tx_byte <= (cand_idx == LAST_CAND) ? 8'h0A : " ";
                        default: tx_byte <= " ";
                    endcase

                    tx_start <= 1'b1;
                    state    <= S_WAIT;
                end
            end

            S_WAIT: begin
                tx_start <= 1'b0;

                if (!tx_start && !tx_busy) begin
                    if (char_idx == 3'd6) begin
                        char_idx <= 3'd0;

                        if (cand_idx == LAST_CAND) begin
                            cand_idx  <= 2'd0;
                            delay_cnt <= 32'd0;
                            state     <= S_PAUSE;
                        end else begin
                            cand_idx <= cand_idx + 2'd1;
                            state    <= S_LOAD;
                        end
                    end else begin
                        char_idx <= char_idx + 3'd1;
                        state    <= S_LOAD;
                    end
                end
            end

            S_PAUSE: begin
                if (delay_cnt >= REPORT_DELAY - 1) begin
                    delay_cnt <= 32'd0;
                    state     <= S_LOAD;
                end else begin
                    delay_cnt <= delay_cnt + 32'd1;
                end
            end

            default: state <= S_LOAD;
        endcase
    end
end

endmodule