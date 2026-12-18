`timescale 1ns / 1ps

// =============================================================
// MODULE: Division-Free Binary-to-BCD & ASCII Converter
// =============================================================

module bin_to_bcd_ascii (
    input  wire [7:0] cur_votes,
    output wire [7:0] ascii_hundreds,
    output wire [7:0] ascii_tens,
    output wire [7:0] ascii_ones
);

reg [3:0] bcd_h, bcd_t, bcd_o;
integer b;

always @(*) begin
    bcd_h = 4'd0;
    bcd_t = 4'd0;
    bcd_o = 4'd0;

    for (b = 7; b >= 0; b = b - 1) begin
        if (bcd_h >= 4'd5) bcd_h = bcd_h + 4'd3;
        if (bcd_t >= 4'd5) bcd_t = bcd_t + 4'd3;
        if (bcd_o >= 4'd5) bcd_o = bcd_o + 4'd3;
        bcd_h = {bcd_h[2:0], bcd_t[3]};
        bcd_t = {bcd_t[2:0], bcd_o[3]};
        bcd_o = {bcd_o[2:0], cur_votes[b]};
    end
end

assign ascii_hundreds = 8'h30 + {4'd0, bcd_h};
assign ascii_tens     = 8'h30 + {4'd0, bcd_t};
assign ascii_ones     = 8'h30 + {4'd0, bcd_o};

endmodule