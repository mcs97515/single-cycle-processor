`timescale 1ns/1ns
module decode_tb;
    reg [31:0] instruction;
    wire [31:0] imm;
    wire [3:0] dest_reg, op1_reg, op2_reg, condition;
    wire is_branch, is_branch_uncond, is_branch_cond, is_halt;
    wire is_load, is_store, is_alu_reg, is_alu_imm, is_mov;
    wire is_mul, is_div, is_movt, is_clr, is_set, is_lsl, is_lsr, is_savf, is_br, reads_dest;
    wire is_push, is_pop;
    wire reg_write_en, mem_read_en, mem_write_en, alu_src_imm, set_flags;
    wire [2:0] alu_op;

    decode dut (
        .instruction      (instruction),
        .imm              (imm),
        .dest_reg         (dest_reg),
        .op1_reg          (op1_reg),
        .op2_reg          (op2_reg),
        .condition        (condition),
        .is_branch        (is_branch),
        .is_branch_uncond (is_branch_uncond),
        .is_branch_cond   (is_branch_cond),
        .is_halt          (is_halt),
        .is_load          (is_load),
        .is_store         (is_store),
        .is_alu_reg       (is_alu_reg),
        .is_alu_imm       (is_alu_imm),
        .is_mov           (is_mov),
        .is_mul           (is_mul),
        .is_div           (is_div),
        .is_movt          (is_movt),
        .is_clr           (is_clr),
        .is_set           (is_set),
        .is_lsl           (is_lsl),
        .is_lsr           (is_lsr),
        .is_savf          (is_savf),
        .is_br            (is_br),
        .is_push          (is_push),
        .is_pop           (is_pop),
        .reads_dest       (reads_dest),
        .reg_write_en     (reg_write_en),
        .mem_read_en      (mem_read_en),
        .mem_write_en     (mem_write_en),
        .alu_src_imm      (alu_src_imm),
        .set_flags        (set_flags),
        .alu_op           (alu_op)
    );

    task check_field;
        input [255:0] name;
        input [31:0] actual;
        input [31:0] expected;
        begin
            if (actual !== expected)
                $display("FAIL: %0s expected %h got %h", name, expected, actual);
            else
                $display("PASS: %0s = %h", name, actual);
        end
    endtask

    initial begin
        $dumpfile("decode_dump.vcd");
        $dumpvars(0, decode_tb);

        // B: unconditional branch, imm=0x0010
        instruction = 32'hC0000010; #1;
        $display("-- B --");
        check_field("dest_reg", dest_reg, 4'h0);
        check_field("op1_reg", op1_reg, 4'h0);
        check_field("op2_reg", op2_reg, 4'h0);
        check_field("imm", imm, 32'h00000010);
        check_field("is_branch", is_branch, 1'b1);
        check_field("is_branch_uncond", is_branch_uncond, 1'b1);
        check_field("is_branch_cond", is_branch_cond, 1'b0);
        check_field("is_halt", is_halt, 1'b0);
        check_field("reg_write_en", reg_write_en, 1'b0);
        check_field("mem_read_en", mem_read_en, 1'b0);
        check_field("mem_write_en", mem_write_en, 1'b0);

        // B.cond: condition=GT(1100), imm=0x0020
        instruction = 32'hC3800020; #1;
        $display("-- B.cond (GT) --");
        check_field("condition", condition, 4'hC);
        check_field("imm", imm, 32'h00000020);
        check_field("is_branch", is_branch, 1'b1);
        check_field("is_branch_uncond", is_branch_uncond, 1'b0);
        check_field("is_branch_cond", is_branch_cond, 1'b1);
        check_field("is_halt", is_halt, 1'b0);
        check_field("reg_write_en", reg_write_en, 1'b0);

        // BR: register-based branch (Rd + imm), not pc-relative, so it is
        // NOT is_branch. It has its own is_br path into steer_branch, and
        // reads Rd on read port 2 (reads_dest).
        instruction = 32'hC4A00000; #1;
        $display("-- BR --");
        check_field("dest_reg", dest_reg, 4'h5);
        check_field("is_branch", is_branch, 1'b0);
        check_field("is_br", is_br, 1'b1);
        check_field("reads_dest", reads_dest, 1'b1);
        check_field("reg_write_en", reg_write_en, 1'b0);
        check_field("is_halt", is_halt, 1'b0);

        // NOP: not a branch, not a halt, no controls asserted
        instruction = 32'hC8000000; #1;
        $display("-- NOP --");
        check_field("is_branch", is_branch, 1'b0);
        check_field("is_halt", is_halt, 1'b0);
        check_field("reg_write_en", reg_write_en, 1'b0);
        check_field("mem_read_en", mem_read_en, 1'b0);
        check_field("mem_write_en", mem_write_en, 1'b0);

        // HALT
        instruction = 32'hD0000000; #1;
        $display("-- HALT --");
        check_field("is_branch", is_branch, 1'b0);
        check_field("is_halt", is_halt, 1'b1);
        check_field("reg_write_en", reg_write_en, 1'b0);

        // ADD (immediate form): dest=A, op1=3, imm=-5 (negative -- sign-extend check)
        instruction = 32'h2346FFFB; #1;
        $display("-- ADD immediate (dest=A, op1=3, imm=-5) --");
        check_field("dest_reg", dest_reg, 4'hA);
        check_field("op1_reg", op1_reg, 4'h3);
        check_field("imm", imm, 32'hFFFFFFFB);
        check_field("is_branch", is_branch, 1'b0);
        check_field("is_halt", is_halt, 1'b0);
        check_field("is_alu_imm", is_alu_imm, 1'b1);
        check_field("is_alu_reg", is_alu_reg, 1'b0);
        check_field("reg_write_en", reg_write_en, 1'b1);
        check_field("mem_read_en", mem_read_en, 1'b0);
        check_field("mem_write_en", mem_write_en, 1'b0);
        check_field("alu_src_imm", alu_src_imm, 1'b1);
        check_field("set_flags", set_flags, 1'b0);
        check_field("alu_op (Add=001)", alu_op, 3'b001);

        // ADD (register form): dest=6, op1=2, op2=7
        instruction = 32'h62C4E000; #1;
        $display("-- ADD register (dest=6, op1=2, op2=7) --");
        check_field("dest_reg", dest_reg, 4'h6);
        check_field("op1_reg", op1_reg, 4'h2);
        check_field("op2_reg", op2_reg, 4'h7);
        check_field("is_branch", is_branch, 1'b0);
        check_field("is_halt", is_halt, 1'b0);
        check_field("is_alu_reg", is_alu_reg, 1'b1);
        check_field("is_alu_imm", is_alu_imm, 1'b0);
        check_field("reg_write_en", reg_write_en, 1'b1);
        check_field("alu_src_imm", alu_src_imm, 1'b0);
        check_field("set_flags", set_flags, 1'b0);
        check_field("alu_op (Add=001)", alu_op, 3'b001);

        // SUB (register form): dest=8, op1=1, op2=2 -- alu_op should differ from ADD
        instruction = 32'h65024000; #1;
        $display("-- SUB register (dest=8, op1=1, op2=2) --");
        check_field("dest_reg", dest_reg, 4'h8);
        check_field("op1_reg", op1_reg, 4'h1);
        check_field("op2_reg", op2_reg, 4'h2);
        check_field("is_alu_reg", is_alu_reg, 1'b1);
        check_field("reg_write_en", reg_write_en, 1'b1);
        check_field("alu_op (Sub=010)", alu_op, 3'b010);

        // AND (immediate form): dest=9, op1=4, imm=0x00FF -- alu_op differs again
        instruction = 32'h272800FF; #1;
        $display("-- AND immediate (dest=9, op1=4, imm=0x00FF) --");
        check_field("dest_reg", dest_reg, 4'h9);
        check_field("op1_reg", op1_reg, 4'h4);
        check_field("imm", imm, 32'h000000FF);
        check_field("is_alu_imm", is_alu_imm, 1'b1);
        check_field("reg_write_en", reg_write_en, 1'b1);
        check_field("alu_src_imm", alu_src_imm, 1'b1);
        check_field("alu_op (And=011)", alu_op, 3'b011);

        // LOAD (offset form): dest=5, pointer(op1)=9, offset=0x0030
        instruction = 32'h80B20030; #1;
        $display("-- LOAD (dest=5, pointer=9, offset=0x30) --");
        check_field("dest_reg", dest_reg, 4'h5);
        check_field("op1_reg (pointer)", op1_reg, 4'h9);
        check_field("imm (offset)", imm, 32'h00000030);
        check_field("is_load", is_load, 1'b1);
        check_field("is_store", is_store, 1'b0);
        check_field("is_alu_imm", is_alu_imm, 1'b0);
        check_field("is_alu_reg", is_alu_reg, 1'b0);
        check_field("is_branch", is_branch, 1'b0);
        check_field("reg_write_en", reg_write_en, 1'b1);
        check_field("mem_read_en", mem_read_en, 1'b1);
        check_field("mem_write_en", mem_write_en, 1'b0);
        check_field("alu_src_imm", alu_src_imm, 1'b1);
        check_field("alu_op (forced Add=001)", alu_op, 3'b001);

        // STOR (offset form): src=5, pointer(op1)=9, offset=0x0040
        instruction = 32'h82B20040; #1;
        $display("-- STOR (src=5, pointer=9, offset=0x40) --");
        check_field("dest_reg (src value reg)", dest_reg, 4'h5);
        check_field("op1_reg (pointer)", op1_reg, 4'h9);
        check_field("imm (offset)", imm, 32'h00000040);
        check_field("is_load", is_load, 1'b0);
        check_field("is_store", is_store, 1'b1);
        check_field("reg_write_en", reg_write_en, 1'b0);
        check_field("mem_read_en", mem_read_en, 1'b0);
        check_field("mem_write_en", mem_write_en, 1'b1);
        check_field("alu_src_imm", alu_src_imm, 1'b1);
        check_field("alu_op (forced Add=001)", alu_op, 3'b001);

        // MOV (CP3): dest=5, imm16=0xBEEF -> 0000000 0101 ... 0xBEEF
        instruction = 32'h00A0BEEF; #1;
        $display("-- MOV R5, #0xBEEF --");
        check_field("is_mov", is_mov, 1'b1);
        check_field("reg_write_en", reg_write_en, 1'b1);
        check_field("dest_reg", dest_reg, 4'h5);
        check_field("imm[15:0]", imm[15:0], 16'hBEEF);
        check_field("is_alu_imm", is_alu_imm, 1'b0);
        check_field("set_flags", set_flags, 1'b0);
        check_field("mem_read_en", mem_read_en, 1'b0);
        check_field("mem_write_en", mem_write_en, 1'b0);
        check_field("is_branch", is_branch, 1'b0);

        // MOVT (0000001) differs from MOV only in bit 25 -- must NOT be MOV
        instruction = 32'h02A0BEEF; #1;
        $display("-- MOVT R5, #0xBEEF (not MOV) --");
        check_field("is_mov", is_mov, 1'b0);
        check_field("is_movt", is_movt, 1'b1);
        check_field("reg_write_en (CP4: MOVT executes)", reg_write_en, 1'b1);
        check_field("reads_dest (keeps Rd low half)", reads_dest, 1'b1);

        // ADD imm (0010001) differs from MOV only in S bit / alu op -- not MOV
        instruction = 32'h22A20001; #1;
        $display("-- ADD R5, R1, #1 (not MOV) --");
        check_field("is_mov", is_mov, 1'b0);
        check_field("is_alu_imm", is_alu_imm, 1'b1);

        // all-zero word is MOV R0, #0 (same as the class emulator)
        instruction = 32'h00000000; #1;
        $display("-- 0x00000000 = MOV R0, #0 --");
        check_field("is_mov", is_mov, 1'b1);
        check_field("dest_reg", dest_reg, 4'h0);

        // ---- CP4: newly executed Special-group instructions ----
        instruction = 32'h04E00000; #1;      // CLR R7 (from bubble_sort.lst)
        $display("-- CLR R7 --");
        check_field("is_clr", is_clr, 1'b1);
        check_field("reg_write_en", reg_write_en, 1'b1);
        check_field("dest_reg", dest_reg, 4'h7);

        instruction = 32'h06600000; #1;      // SET R3
        $display("-- SET R3 --");
        check_field("is_set", is_set, 1'b1);
        check_field("reg_write_en", reg_write_en, 1'b1);

        instruction = 32'h08880001; #1;      // LSL R4, R4, #1 (mul_microcode.lst)
        $display("-- LSL R4, R4, #1 --");
        check_field("is_lsl", is_lsl, 1'b1);
        check_field("is_lsr", is_lsr, 1'b0);
        check_field("reg_write_en", reg_write_en, 1'b1);
        check_field("set_flags (shifts set none)", set_flags, 1'b0);

        instruction = 32'h0B20001F; #1;      // LSR R9, R0, #31 (mul_microcode.lst)
        $display("-- LSR R9, R0, #31 --");
        check_field("is_lsr", is_lsr, 1'b1);
        check_field("imm[4:0] = shift", imm[4:0], 5'd31);

        instruction = 32'h1D200000; #1;      // SAVF R9 (mul_microcode.lst)
        $display("-- SAVF R9 --");
        check_field("is_savf", is_savf, 1'b1);
        check_field("reads_dest (flags come from Rd)", reads_dest, 1'b1);
        check_field("reg_write_en (writes flags, not a register)", reg_write_en, 1'b0);

        instruction = 32'h82460000; #1;      // STOR R2, R3
        $display("-- STOR reads Rd --");
        check_field("reads_dest", reads_dest, 1'b1);

        instruction = 32'h60402000; #1;      // MUL R2, R0, R1
        $display("-- MUL R2, R0, R1 --");
        check_field("is_mul", is_mul, 1'b1);
        check_field("is_alu_reg", is_alu_reg, 1'b1);
        check_field("set_flags", set_flags, 1'b0);

        instruction = 32'h30400007; #1;      // MULS R2, R0, #7
        $display("-- MULS R2, R0, #7 --");
        check_field("is_mul", is_mul, 1'b1);
        check_field("is_alu_imm", is_alu_imm, 1'b1);
        check_field("set_flags", set_flags, 1'b1);

        check_field("MULS is not DIV", is_div, 1'b0);

        instruction = 32'h6E402000; #1;      // DIV R2, R0, R1
        $display("-- DIV R2, R0, R1 --");
        check_field("is_div", is_div, 1'b1);
        check_field("is_mul", is_mul, 1'b0);
        check_field("is_alu_reg", is_alu_reg, 1'b1);
        check_field("set_flags", set_flags, 1'b0);
        check_field("op2_reg", op2_reg, 4'h1);

        instruction = 32'h2E400007; #1;      // DIV R2, R0, #7
        $display("-- DIV R2, R0, #7 --");
        check_field("is_div", is_div, 1'b1);
        check_field("is_alu_imm", is_alu_imm, 1'b1);
        check_field("set_flags", set_flags, 1'b0);

        instruction = 32'h3E40FFFF; #1;      // DIVS R2, R0, #-1
        $display("-- DIVS R2, R0, #-1 --");
        check_field("is_div", is_div, 1'b1);
        check_field("is_alu_imm", is_alu_imm, 1'b1);
        check_field("set_flags", set_flags, 1'b1);
        check_field("imm sign-extended", imm, 32'hFFFFFFFF);

        instruction = 32'h7E402000; #1;      // DIVS R2, R0, R1
        $display("-- DIVS R2, R0, R1 --");
        check_field("is_div", is_div, 1'b1);
        check_field("is_alu_reg", is_alu_reg, 1'b1);
        check_field("set_flags", set_flags, 1'b1);

        instruction = 32'h42A00000; #1;      // PUSH R5
        $display("-- PUSH R5 --");
        check_field("is_push", is_push, 1'b1);
        check_field("op1_reg = R13 (stack pointer)", op1_reg, 4'hD);
        check_field("reads_dest (Rd on port 2)", reads_dest, 1'b1);
        check_field("mem_write_en", mem_write_en, 1'b1);
        check_field("reg_write_en (R13 goes through stack_unit)", reg_write_en, 1'b0);
        check_field("set_flags", set_flags, 1'b0);

        instruction = 32'h44E00000; #1;      // POP R7
        $display("-- POP R7 --");
        check_field("is_pop", is_pop, 1'b1);
        check_field("op1_reg = R13 (stack pointer)", op1_reg, 4'hD);
        check_field("dest_reg", dest_reg, 4'h7);
        check_field("mem_read_en", mem_read_en, 1'b1);
        check_field("reg_write_en (Rd)", reg_write_en, 1'b1);
        check_field("mem_write_en", mem_write_en, 1'b0);
        check_field("set_flags", set_flags, 1'b0);

        instruction = 32'h22000001; #1;      // ADD R0, R0, #1 -- not a multiply
        $display("-- ADD is not MUL or DIV --");
        check_field("is_mul", is_mul, 1'b0);
        check_field("is_div", is_div, 1'b0);

        $finish;
    end
endmodule
