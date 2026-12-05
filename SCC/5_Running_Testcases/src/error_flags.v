// Error flags (WB stage).
//
// What: drives the top-level err_f output.
// Why: the ISA's error indication is 2'b00 while running, 2'b01 for a normal
// HALT and 2'b10 for an error. The class testbench, and testbenches from
// other groups, wait on err_f to know the program has ended.
// How: err_f is 2'b10 once div_error is set (a DIV or DIVS by zero, which
// stops the core), 2'b01 while halt_f is high, and 2'b00 otherwise.

module error_flags (
    input            halt_f,     // real HALT
    input            div_error,  // a DIV or DIVS by zero happened
    output reg [1:0] err_f       // 00 running, 01 HALT, 10 error
);

    always @(*) begin
        if (div_error)
            err_f = 2'b10;
        else if (halt_f)
            err_f = 2'b01;
        else
            err_f = 2'b00;
    end

endmodule
