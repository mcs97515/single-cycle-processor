// MAIN FILE - CONDITIONAL BRANCH RESOLUTION (EXE stage)
//
// Decides whether a B.cond is taken, from the condition field (instruction
// bits 24-21) and the current NZCV flags. Encodings and tests match the
// class emulator (SCC/Emulator/src/emulator.rs):
//   0000 EQ  Z         0001 NE  !Z        0010 HS/CS  C      0011 LO/CC  !C
//   0100 MI  N         0101 PL  !N        0110 VS     V      0111 VC     !V
//   1000 HI  !Z & C    1001 LS  !(HI)     1010 GE  N==V      1011 LT  N!=V
//   1100 GT  !Z & N==V 1101 LE  !(GT)     1110 AL  always    1111 NV  always (as emulator)
//
// Unconditional B is NOT handled here -- it is predicted in IF by
// branch_predict.v and never reaches the EXE stage's branch logic.

module branch_resolve (
    input        is_branch_cond,
    input  [3:0] condition,
    input        n,
    input        z,
    input        c,
    input        v,
    output       cond_taken
);

    reg pass;

    always @(*) begin
        case (condition)
            4'b0000: pass = z;
            4'b0001: pass = ~z;
            4'b0010: pass = c;
            4'b0011: pass = ~c;
            4'b0100: pass = n;
            4'b0101: pass = ~n;
            4'b0110: pass = v;
            4'b0111: pass = ~v;
            4'b1000: pass = ~z & c;
            4'b1001: pass = ~(~z & c);
            4'b1010: pass = (n == v);
            4'b1011: pass = (n != v);
            4'b1100: pass = ~z & (n == v);
            4'b1101: pass = ~(~z & (n == v));
            default: pass = 1'b1;       // 1110 AL, 1111 NV
        endcase
    end

    assign cond_taken = is_branch_cond & pass;

endmodule
