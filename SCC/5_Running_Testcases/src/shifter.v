// Shifter (EXE stage).
//
// What: computes LSL and LSR.
// Why: shifts are their own instructions in the ISA and do not go through
// the ALU.
// How: LSL Rd, Rs, #imm shifts Rs left by imm, and LSR shifts it right with
// zeros shifted in. The shift amount is imm[4:0], as in the class emulator.
// Shifts set no flags. steer_wb picks this result for LSL and LSR.

module shifter (
    input      [31:0] a,          // Rs value
    input      [31:0] imm,        // decode's immediate, low 5 bits are the amount
    input             is_lsr,     // 1 for LSR, 0 for LSL
    output reg [31:0] result      // a << amount or a >> amount (logical)
);

    always @(*) begin
        if (is_lsr)
            result = a >> imm[4:0];
        else
            result = a << imm[4:0];
    end

endmodule
