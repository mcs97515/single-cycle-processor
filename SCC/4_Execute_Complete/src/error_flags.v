// Error flags (WB stage).
//
// What: drives the top-level err_f output.
// Why: the core has no error conditions defined yet, so err_f is 2'b00. It
// is its own module so the SCC level has no logic, and real error checks
// can be added here later.
// How: a constant. An always block needs an input to change before it runs,
// and a constant has none, so this one output uses assign.

module error_flags (
    output [1:0] err_f
);

    assign err_f = 2'b00;

endmodule
