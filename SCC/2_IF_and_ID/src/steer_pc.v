//Module to calculate the next PC value based on the current PC and branch target
//If Branching = 1, the next PC will be the branch target, otherwise it will be PC + 4

module steer_pc (
    input  [31:0] pc,
    input  [31:0] branch_target,
    input  branching,
    output [31:0] pc_in
);

    wire [31:0] pc_plus4;

    adder u_adder(.a(pc), .b(32'd4), .sum(pc_plus4));
    mux2 u_mux(.in0(pc_plus4), .in1(branch_target), .sel(branching), .out(pc_in));
endmodule
