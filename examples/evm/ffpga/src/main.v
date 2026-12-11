`timescale 1ns / 1ps

// =============================================================
// MODULE: Top-Level Electronic Voting Machine
// =============================================================

(* top *)
module main #(
    parameter NUM_CANDIDATES = 4,
    parameter VOTE_WIDTH     = 8,
    parameter CLK_FREQ       = 50_000_000,
    parameter BAUD_RATE      = 115200,
    parameter DEBOUNCE_COUNT = 500_000,
    parameter REPORT_DELAY   = 50_000_000
)(
    (* iopad_external_pin, clkbuf_inhibit *) input  wire clk,
    (* iopad_external_pin *)  output wire  clk_en,
    (* iopad_external_pin *)  input  wire  rst,
    (* iopad_external_pin *)  input  wire  mode,
    (* iopad_external_pin *)  input  wire [NUM_CANDIDATES-1:0] vote_btn,
    (* iopad_external_pin *)  output wire  uart_tx,
    (* iopad_external_pin *)  output wire  uart_tx_en,
    (* iopad_external_pin *)  output wire  mode_led,
    (* iopad_external_pin *)  output wire  mode_led_en
);
// Hardware Output Enables
assign clk_en      = 1'b1;
assign uart_tx_en  = 1'b1;
assign mode_led_en = 1'b1;

// Internal Interconnect Wires
wire                      rst_sync;
wire                      current_mode;
wire                      mode_pulse;
wire [NUM_CANDIDATES-1:0] btn_pulse;
wire [1:0]                cand_idx;
wire [VOTE_WIDTH-1:0]     cur_votes;
wire [7:0]                ascii_hundreds;
wire [7:0]                ascii_tens;
wire [7:0]                ascii_ones;
wire                      tx_start;
wire [7:0]                tx_byte;
wire                      tx_busy;

// Mode Push-Button (F2) Debouncer
button_debouncer #(
    .DEBOUNCE_LIMIT(DEBOUNCE_COUNT)
) u_mode_deb (
    .clk       (clk),
    .rst       (rst_sync),
    .btn_in    (mode),
    .btn_pulse (mode_pulse)
);

// Reset Synchronizer, Mode Toggle & LED Heartbeat Controller
mode_and_led_ctrl #(
    .CLK_FREQ(CLK_FREQ)
) u_mode_ctrl (
    .clk          (clk),
    .rst          (rst),
    .mode_pulse   (mode_pulse),
    .rst_sync     (rst_sync),
    .current_mode (current_mode),
    .mode_led     (mode_led)
);

// Candidate Push-Buttons (F1, F0, F18, F17) Debouncers
genvar i;
generate
    for (i = 0; i < NUM_CANDIDATES; i = i + 1) begin : gen_debouncers
        button_debouncer #(
            .DEBOUNCE_LIMIT(DEBOUNCE_COUNT)
        ) u_deb (
            .clk       (clk),
            .rst       (rst_sync),
            .btn_in    (vote_btn[i]),
            .btn_pulse (btn_pulse[i])
        );
    end
endgenerate

// Parameterized Candidate Vote Counters
vote_counter_unit #(
    .NUM_CANDIDATES (NUM_CANDIDATES),
    .VOTE_WIDTH     (VOTE_WIDTH)
) u_vote_counters (
    .clk          (clk),
    .rst_sync     (rst_sync),
    .current_mode (current_mode),
    .btn_pulse    (btn_pulse),
    .cand_idx     (cand_idx),
    .cur_votes    (cur_votes)
);

// Binary-to-BCD & ASCII Digit Converter
bin_to_bcd_ascii u_bcd_ascii (
    .cur_votes      (cur_votes),
    .ascii_hundreds (ascii_hundreds),
    .ascii_tens     (ascii_tens),
    .ascii_ones     (ascii_ones)
);

// Result Mode UART String Formatter FSM
result_uart_formatter #(
    .REPORT_DELAY(REPORT_DELAY)
) u_result_fsm (
    .clk            (clk),
    .rst_sync       (rst_sync),
    .current_mode   (current_mode),
    .tx_busy        (tx_busy),
    .ascii_hundreds (ascii_hundreds),
    .ascii_tens     (ascii_tens),
    .ascii_ones     (ascii_ones),
    .cand_idx       (cand_idx),
    .tx_start       (tx_start),
    .tx_byte        (tx_byte)
);

// UART Serial Transmitter
uart_tx #(
    .CLKS_PER_BIT(CLK_FREQ / BAUD_RATE)
) u_uart_tx (
    .clk       (clk),
    .rst       (rst_sync),
    .tx_start  (tx_start),
    .tx_byte   (tx_byte),
    .tx_serial (uart_tx),
    .tx_busy   (tx_busy)
);

endmodule