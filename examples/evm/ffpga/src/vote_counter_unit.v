`timescale 1ns / 1ps

// =============================================================
// MODULE: Parameterized Candidate Vote Counters
// =============================================================

module vote_counter_unit #(
    parameter NUM_CANDIDATES = 4,
    parameter VOTE_WIDTH     = 8
)(
    input  wire                      clk,
    input  wire                      rst_sync,
    input  wire                      current_mode,
    input  wire [NUM_CANDIDATES-1:0] btn_pulse,
    input  wire [1:0]                cand_idx,
    output wire [VOTE_WIDTH-1:0]     cur_votes
);

    
wire single_press = (btn_pulse != {NUM_CANDIDATES{1'b0}}) &&
                    ((btn_pulse & (btn_pulse - 1'b1)) == {NUM_CANDIDATES{1'b0}});

reg [VOTE_WIDTH-1:0] vote_count [0:NUM_CANDIDATES-1];
integer k;

initial begin
    for (k = 0; k < NUM_CANDIDATES; k = k + 1)
        vote_count[k] = {VOTE_WIDTH{1'b0}};
end

always @(posedge clk) begin
    if (rst_sync) begin
        for (k = 0; k < NUM_CANDIDATES; k = k + 1)
            vote_count[k] <= {VOTE_WIDTH{1'b0}};
    end
    else if (current_mode == 1'b0 && single_press) begin
        for (k = 0; k < NUM_CANDIDATES; k = k + 1) begin
            if (btn_pulse[k] && (vote_count[k] != {VOTE_WIDTH{1'b1}}))
                vote_count[k] <= vote_count[k] + 1'b1;
        end
    end
end

assign cur_votes = vote_count[cand_idx];

endmodule