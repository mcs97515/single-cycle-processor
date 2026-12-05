// ALU (EXE stage).
//
// What: computes the result and the N, Z, C, V flags for the ALU operations.
// Why: arithmetic and logic instructions, and the LOAD/STOR address, all come
// from here. The flags must match the class emulator, since programs are
// checked against it.
// How: alu_op is the instruction's operation field (bits 27-25). Decode
// forces ADD for LOAD and STOR.
//   001 ADD   010 SUB   011 AND   100 OR   101 XOR   110 NOT (of a)
//   000 MUL has no hardware here because multiplies run as microcode, so the
//   result is 0. 111 is unused in the ISA and also gives 0.
// Flags, as in the emulator: N is bit 31 and Z means the result is 0 for
// every operation. ADD gives C as the carry out and V as signed overflow.
// SUB gives C as a borrow (a < b, unsigned) and V as signed overflow.
// Logic operations clear C and V. Decode's set_flags decides whether the
// flags register keeps them.

module alu (
    input      [31:0] a,
    input      [31:0] b,
    input      [2:0]  alu_op,
    output reg [31:0] result,
    output reg        n,
    output reg        z,
    output reg        c,
    output reg        v
);

    reg [32:0] sum;     // a + b with the carry out in bit 32
    reg [31:0] diff;    // a - b

    always @(*) begin
        sum  = {1'b0, a} + {1'b0, b};
        diff = a - b;
        c = 1'b0;
        v = 1'b0;
        case (alu_op)
            3'b001: begin
                result = sum[31:0];
                c = sum[32];
                v = (a[31] == b[31]) && (result[31] != a[31]);
            end
            3'b010: begin
                result = diff;
                c = (a < b);
                v = (a[31] != b[31]) && (result[31] != a[31]);
            end
            3'b011: result = a & b;
            3'b100: result = a | b;
            3'b101: result = a ^ b;
            3'b110: result = ~a;
            default: result = 32'h0;
        endcase
        n = result[31];
        z = (result == 32'h0);
    end

endmodule
