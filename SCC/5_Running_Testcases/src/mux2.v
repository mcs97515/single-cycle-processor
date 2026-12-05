// Two-input mux.
//
// What: out = in0 when sel is 0, in1 when sel is 1. WIDTH bits wide (32 by
// default).
// Why: the steering modules (steer_pc, steer_alu_b, steer_inst,
// steer_rf_read2, branch_predict) are built from it.
// How: one combinational select.

module mux2 #(
    parameter WIDTH = 32
) (
    input      [WIDTH-1:0] in0,  // picked when sel = 0
    input      [WIDTH-1:0] in1,  // picked when sel = 1
    input                  sel,  // select
    output reg [WIDTH-1:0] out   // in0 or in1
);

    always @(*) begin
        if (sel)
            out = in1;
        else
            out = in0;
    end

endmodule
