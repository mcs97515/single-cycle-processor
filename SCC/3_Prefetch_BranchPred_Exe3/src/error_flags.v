// Drives the top-level err_f output. No error conditions are defined for
// the core yet, so err_f stays 2'b00. Kept as its own module so scc.v has
// no logic (CP2 feedback); real error detection replaces the tie here.

module error_flags (
    output [1:0] err_f
);

    assign err_f = 2'b00;

endmodule
