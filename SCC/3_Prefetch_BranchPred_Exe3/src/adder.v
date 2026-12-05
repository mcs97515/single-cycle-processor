// 32-bit adder module (a + b = sum)
module adder #(
    parameter WIDTH = 32
) (
    input  [WIDTH-1:0] a,
    input  [WIDTH-1:0] b,
    output [WIDTH-1:0] sum
);

    assign sum = a + b;

endmodule
