// Adder.
//
// What: sum = a + b, WIDTH bits wide (32 by default), carry out dropped.
// Why: the PC+4 and branch target adders in IF use it.
// How: one combinational add.

module adder #(
    parameter WIDTH = 32
) (
    input      [WIDTH-1:0] a,   // first operand
    input      [WIDTH-1:0] b,   // second operand
    output reg [WIDTH-1:0] sum  // a + b
);

    always @(*) begin
        sum = a + b;
    end

endmodule
