// MAIN FILE - ALU MODULE (EXE stage)
//
// alu_op is the ISA's ALU-OC field (instruction bits 27-25), passed through
// by decode.v (forced to ADD for LOAD/STOR address calculation):
//   000 MUL (low 32 bits; the upper half -> R12 is CP4 work)
//   001 ADD   010 SUB   011 AND   100 OR   101 XOR   110 NOT (~a)
//   111 DIV -- reserved/undefined in the ISA, result 0
//
// Flags follow the class emulator (SCC/Emulator/src/emulator.rs) exactly:
//   N = result[31], Z = (result == 0) for every op
//   ADD: C = unsigned carry out, V = signed overflow
//   SUB: C = unsigned BORROW (a < b) -- Rust's overflowing_sub
//   MUL: C = product didn't fit in 32 bits unsigned, V = didn't fit signed
//   logic ops: C = V = 0
// Whether the flags register actually latches these is decided by decode's
// set_flags (bit 28 / the "S" mnemonics, and CMP).

module alu (
    input  [31:0] a,
    input  [31:0] b,
    input  [2:0]  alu_op,
    output reg [31:0] result,
    output reg n,
    output reg z,
    output reg c,
    output reg v
);

    wire [32:0] sum      = {1'b0, a} + {1'b0, b};
    wire [31:0] diff     = a - b;
    wire [63:0] upper_product    = a * b;
    wire signed [63:0] signed_product = $signed(a) * $signed(b);

    always @(*) begin
        c = 1'b0;
        v = 1'b0;
        case (alu_op)
            3'b000: begin
                result = upper_product[31:0];
                c = (upper_product[63:32] != 32'h0);
                v = (signed_product > 64'sh7FFFFFFF) || (signed_product < -64'sh80000000);
            end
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
