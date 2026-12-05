`timescale 1ns/1ns
// alu unit test: result + NZCV for every op (CP4: op 000 MUL has no ALU
// datapath -- MUL/MULS run as microcode -- so it must produce 0), including the edge cases that
// set C and V. Expected values follow the class emulator's rules
// and ISA F2026.3. SUB's C is the carry out (C=1 when a >= b unsigned),
// the same as ARM.
module alu_tb;
    reg  [31:0] a = 0, b = 0;
    reg  [2:0]  alu_op = 0;
    wire [31:0] result;
    wire n, z, c, v;

    alu dut (.a(a), .b(b), .alu_op(alu_op), .result(result), .n(n), .z(z), .c(c), .v(v));

    integer passes = 0, fails = 0;

    task t;
        input [255:0] name;
        input [2:0]   op;
        input [31:0]  in_a;
        input [31:0]  in_b;
        input [31:0]  exp_result;
        input [3:0]   exp_nzcv;
        begin
            alu_op = op; a = in_a; b = in_b; #1;
            if (result !== exp_result || {n, z, c, v} !== exp_nzcv) begin
                $display("FAIL: %0s: got %h NZCV=%b, expected %h NZCV=%b",
                         name, result, {n, z, c, v}, exp_result, exp_nzcv);
                fails = fails + 1;
            end else begin
                $display("PASS: %0s = %h NZCV=%b", name, result, {n, z, c, v});
                passes = passes + 1;
            end
        end
    endtask

    localparam MUL = 3'b000, ADD = 3'b001, SUB = 3'b010, AND = 3'b011,
               OR  = 3'b100, XOR = 3'b101, NOT = 3'b110, DIV = 3'b111;

    initial begin
        $dumpfile("alu_dump.vcd");
        $dumpvars(0, alu_tb);

        t("ADD 1+4",               ADD, 32'd1,        32'd4,        32'd5,        4'b0000);
        t("ADD carry to zero",     ADD, 32'hFFFFFFFF, 32'd1,        32'h0,        4'b0110);
        t("ADD signed overflow",   ADD, 32'h7FFFFFFF, 32'd1,        32'h80000000, 4'b1001);
        t("ADD neg imm (-1)",      ADD, 32'd5,        32'hFFFFFFFF, 32'd4,        4'b0010);
        t("SUB 1-4 (a < b, C=0)",  SUB, 32'd1,        32'd4,        32'hFFFFFFFD, 4'b1000);
        t("SUB 4-4 (zero, C=1)",   SUB, 32'd4,        32'd4,        32'h0,        4'b0110);
        t("SUB 2-1 (C=1)",         SUB, 32'd2,        32'd1,        32'd1,        4'b0010);
        t("SUB signed overflow",   SUB, 32'h80000000, 32'd1,        32'h7FFFFFFF, 4'b0011);
        t("SUB 0-FFFFFFFF (C=0)",  SUB, 32'h0,        32'hFFFFFFFF, 32'd1,        4'b0000);
        t("AND",                   AND, 32'hF0F0F0F0, 32'h0FF00FF0, 32'h00F000F0, 4'b0000);
        t("OR",                    OR,  32'hF0000000, 32'h0000000F, 32'hF000000F, 4'b1000);
        t("XOR to zero",           XOR, 32'h12345678, 32'h12345678, 32'h0,        4'b0100);
        t("NOT 0",                 NOT, 32'h0,        32'h0,        32'hFFFFFFFF, 4'b1000);
        t("op 000 (MUL) -> 0: multiply is microcode-only", MUL, 32'd3, 32'd5, 32'h0, 4'b0100);
        t("DIV reserved -> 0",     DIV, 32'd8,        32'd2,        32'h0,        4'b0100);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
