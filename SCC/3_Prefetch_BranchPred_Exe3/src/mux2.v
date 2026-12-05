// 32-bit mux module (if sel = 0, out = in0; if sel = 1, out = in1)
module mux2 #(
    parameter WIDTH = 32
) (
    input  [WIDTH-1:0] in0,
    input  [WIDTH-1:0] in1,
    input  sel,
    output [WIDTH-1:0] out
);

    assign out = sel ? in1 : in0;

endmodule
