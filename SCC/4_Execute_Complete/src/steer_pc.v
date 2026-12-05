// Next PC select (IF stage).
//
// What: gives the address of the next instruction.
// Why: the PC moves to PC+4 unless a branch redirects it.
// How: an adder makes PC+4 and a mux picks the branch target when
// branching is 1.

module steer_pc (
    input  [31:0] pc,
    input  [31:0] branch_target,
    input         branching,
    output [31:0] pc_in             // next PC, into program_counter
);

    wire [31:0] pc_plus4;

    adder u_adder (
        .a   (pc),
        .b   (32'd4),
        .sum (pc_plus4)
    );

    mux2 u_mux (
        .in0 (pc_plus4),
        .in1 (branch_target),
        .sel (branching),
        .out (pc_in)
    );

endmodule
