// Generated from not.ffpga by utils/open_flow/convert.py
// Joins the design's in, out and output-enable ports into pads for the open-source flow.
module not_open (
    output wire gpio16,
    input wire gpio17
);
    wire n_LED;
    wire n_LED_en;
    assign gpio16 = n_LED;
    not_gate core (
        .LED({n_LED}),
        .LED_en({n_LED_en}),
        .in({gpio17})
    );
endmodule
