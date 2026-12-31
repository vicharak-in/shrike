// Generated from xor.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module xor_open (
    output wire gpio16,
    input wire gpio17,
    input wire gpio18
);
    wire n_LED;
    wire n_LED_en;
    assign gpio16 = n_LED;
    xor_gate core (
        .LED({n_LED}),
        .LED_en({n_LED_en}),
        .a({gpio17}),
        .b({gpio18})
    );
endmodule
