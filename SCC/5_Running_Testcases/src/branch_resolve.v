// Conditional branch resolution (EXE stage).
//
// What: decides whether a B.cond is taken.
// Why: a conditional branch depends on the flags, which are only known at
// this point, so it cannot be predicted in IF the way B is.
// How: the condition field (bits 24-21) picks a test of the current NZCV
// flags. The codes and tests match the class emulator:
//   0000 EQ  Z           0001 NE  not Z       0010 HS  C        0011 LO  not C
//   0100 MI  N           0101 PL  not N       0110 VS  V        0111 VC  not V
//   1000 HI  not Z and C 1001 LS  not HI      1010 GE  N = V    1011 LT  N != V
//   1100 GT  not Z and N = V                  1101 LE  not GT
//   1110 AL  always      1111 NV  always (the emulator treats it the same)
// The result only counts when the current instruction is a B.cond.

module branch_resolve (
    input            is_branch_cond,  // current instruction is B.cond
    input      [3:0] condition,       // condition field, bits 24-21
    input            n,               // program flag N
    input            z,               // program flag Z
    input            c,               // program flag C
    input            v,               // program flag V
    output reg       cond_taken       // B.cond condition is true
);

    reg pass;   // the condition holds for the current flags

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
            default: pass = 1'b1;
        endcase
        cond_taken = is_branch_cond & pass;
    end

endmodule
