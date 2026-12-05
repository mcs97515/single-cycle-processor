`timescale 1ns/1ns
//
// CP5 testbench: PUSH and POP (ISA F2026.3) on the full scc_f26_top.
//
// Build:  make ucode
//         make asm ASM=testbenches/cp5_stack.asm
//         make run TB=cp5_stack_tb
//
// cp5_stack.asm stores 31 result words from 0x800. The expected values are
// the ones in the program's comments, and the same program matches the class
// emulator over all of memory (make prog ASM=testbenches/cp5_stack.asm).
// It covers: R13 at reset, last in first out, POP on an empty stack, S set
// by exactly the 16th PUSH, PUSH while full, popping back to empty, S
// through SAVF and MOVF, MULS and DIVS leaving S alone, PUSH and POP leaving
// NZCV alone, and PUSH R13 / POP R13.
// Also checked: the 16 stack words at 0xFFC0 hold what the program pushed,
// and R13 changes only on PUSH and POP.

module cp5_stack_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire halt_f;
    wire [1:0] err_f;
    wire [31:0] inst_mem_v;
    wire [31:0] data_mem_in_v;

    scc_f26_top #(.MEM_FILE("cp5_stack.mem")) dut (
        .clk           (clk),
        .clk_en        (clk_en),
        .rst           (rst),
        .halt_f        (halt_f),
        .err_f         (err_f),
        .inst_mem_v    (inst_mem_v),
        .data_mem_in_v (data_mem_in_v)
    );

    always #5 clk = ~clk;

    localparam NWORDS = 31;

    wire [31:0] pc  = dut.u_scc.inst_mem_addr_v;
    wire [31:0] r13 = dut.u_scc.u_regs.u_register_file.regs[13];

    function [31:0] word_at;
        input [15:0] addr;
        word_at = {dut.u_memory.mem[addr], dut.u_memory.mem[addr + 16'd1],
                   dut.u_memory.mem[addr + 16'd2], dut.u_memory.mem[addr + 16'd3]};
    endfunction

    integer passes = 0, fails = 0;
    task check;
        input [255:0] name;
        input [31:0] actual;
        input [31:0] expected;
        begin
            if (actual !== expected) begin
                $display("FAIL: %0s expected %h got %h", name, expected, actual);
                fails = fails + 1;
            end else begin
                $display("PASS: %0s = %h", name, actual);
                passes = passes + 1;
            end
        end
    endtask

    reg [31:0] EXP [0:NWORDS-1];
    initial begin
        EXP[ 0] = 32'h0000FFC0;   // R13 starts at the stack base
        EXP[ 1] = 32'h00000000;   // S = 0
        EXP[ 2] = 32'h00000008;   // NZCV unchanged, S = 0
        EXP[ 3] = 32'h0000FFCC;   // three words pushed
        EXP[ 4] = 32'h00000011;   // first push at the base
        EXP[ 5] = 32'h00000033;   // third push at base + 8
        EXP[ 6] = 32'h00000033;
        EXP[ 7] = 32'h00000022;
        EXP[ 8] = 32'h00000011;
        EXP[ 9] = 32'h0000FFC0;   // back to empty
        EXP[10] = 32'h00000000;
        EXP[11] = 32'h0000FFC0;
        EXP[12] = 32'h00000008;   // NZCV still from the CMP
        EXP[13] = 32'h00000006;   // 15 pushed: S = 0 (Z, C from the SUBS)
        EXP[14] = 32'h00000016;   // S = 1
        EXP[15] = 32'h00010000;   // full
        EXP[16] = 32'h00010000;
        EXP[17] = 32'h0000AAAA;   // top word replaced
        EXP[18] = 32'h00000016;   // S still 1
        EXP[19] = 32'h0000AAAA;
        EXP[20] = 32'h0000FFFC;
        EXP[21] = 32'h00000006;   // S = 0
        EXP[22] = 32'h00000F69;   // 0x100 + ... + 0x10E
        EXP[23] = 32'h0000FFC0;   // empty again
        EXP[24] = 32'h0000001F;   // S and NZCV all set
        EXP[25] = 32'h00000010;   // S kept by MULS
        EXP[26] = 32'h00000010;   // S kept by DIVS
        EXP[27] = 32'h00000000;   // SAVF clears S
        EXP[28] = 32'h0000FFC4;
        EXP[29] = 32'h0000FFC0;   // the value pushed
        EXP[30] = 32'h0000FFC0;
    end

    // R13 may only change on a PUSH or POP
    reg [31:0] r13_before;
    reg        was_stack;
    integer    n_push = 0, n_pop = 0, n_bad_r13 = 0;
    always @(posedge clk) if (!rst && clk_en) begin
        r13_before = r13;
        was_stack  = dut.u_scc.id_is_push | dut.u_scc.id_is_pop;
        if (dut.u_scc.id_is_push) n_push = n_push + 1;
        if (dut.u_scc.id_is_pop)  n_pop  = n_pop + 1;
        #1;
        if (!was_stack && r13 !== r13_before) begin
            $display("R13 changed without PUSH or POP: %h -> %h at PC %h", r13_before, r13, pc);
            n_bad_r13 = n_bad_r13 + 1;
        end
    end

    integer i;

    initial begin
        $dumpfile("cp5_stack_dump.vcd");
        $dumpvars(0, cp5_stack_tb);

        repeat (3) @(posedge clk);
        #1;   // release reset just after the edge, never on it
        rst = 1'b0;

        fork : run
            begin wait (halt_f === 1'b1); disable run; end
            begin
                repeat (20000) @(posedge clk);
                $display("FAIL: timeout, no HALT (PC=%h)", pc);
                fails = fails + 1;
                disable run;
            end
        join
        @(negedge clk);

        for (i = 0; i < NWORDS; i = i + 1)
            check("result word", word_at(16'h800 + 4*i), EXP[i]);

        // what is left in the stack words: 0xFFC0 holds the PUSH R13 value,
        // 0xFFC4 to 0xFFF8 the fill values 0x101 to 0x10E, 0xFFFC the word
        // written by the PUSH while full
        check("stack word 0xFFC0", word_at(16'hFFC0), 32'h0000FFC0);
        for (i = 1; i < 15; i = i + 1)
            check("stack word (fill value)", word_at(16'hFFC0 + 4*i), 32'h100 + i);
        check("stack word 0xFFFC", word_at(16'hFFFC), 32'h0000AAAA);

        check("PUSH count", n_push, 3 + 16 + 1 + 1);
        check("POP count",  n_pop,  3 + 1 + 1 + 15 + 1);
        check("R13 changed without PUSH or POP", n_bad_r13, 0);
        check("word at PC is HALT", inst_mem_v, 32'hD0000000);
        check("err_f (01 = HALT)", err_f, 2'b01);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
