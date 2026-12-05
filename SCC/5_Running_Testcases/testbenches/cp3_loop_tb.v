`timescale 1ns/1ns
//
// CP3 demo testbench -- runs the handout's simple loop program on the full
// scc_f26_top (SCC core + memory model) and self-checks the result.
//
// Program: cp3_loop.asm, assembled by the class assembler into cp3_loop.mem
// (make asm ASM=testbenches/cp3_loop.asm). Address map (from cp3_loop.lst):
//   0x00 MOV  R2, #0          0x18 ADD  R2, R2, #1
//   0x04 MOV  R0, #0  (start) 0x1C MOV  R3, #0x100
//   0x08 MOV  R1, #4          0x20 STOR R2, R3      (R2 -> R2DATA)
//   0x0C ADD  R0, R0, #1      0x24 CMP  R2, #2
//   0x10 CMP  R0, R1          0x28 B.eq done
//   0x14 B.ne inner (0x0C)    0x2C B    start (0x04)
//   0x30 HALT (done)          0x100 R2DATA: FCB 0x12345678
//
// Checks (numbers refer to the CP3 checksheet):
//   (3) reset is held high for exactly 3 clocks
//   (4)/(8) B.ne is taken/not-taken from the flags CMP set: taken 6 times,
//       falls through 2 times; the inner ADD at 0x0C runs 8 times (4 per pass)
//   (9) B at 0x2C is predicted in IF with ZERO cycles: while B.eq at 0x28
//       falls through, the second instruction port prefetches 0x2C, sees the
//       B, and the PC goes 0x28 -> 0x04 directly. The B is never fetched as
//       the current instruction (PC never equals 0x2C), so it never reaches
//       decode's controls, the ALU, the flags, or branch_resolve
//   (6) R2DATA is overwritten each pass: 1 after the first STOR, 2 after the second
//   (5)/(7) the program halts at 0x30 with R2 = 2 and R2DATA (mem[0x100]) =
//       0x00000002, read straight out of the memory model
//   plus: total cycle count = 39 instructions before HALT (any extra/missing
//   cycle means a branch went the wrong way or the B cost a cycle)

module cp3_loop_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire halt_f;
    wire [1:0] err_f;
    wire [31:0] inst_mem_v;
    wire [31:0] data_mem_in_v;

    scc_f26_top #(.MEM_FILE("cp3_loop.mem")) dut (
        .clk           (clk),
        .clk_en        (clk_en),
        .rst           (rst),
        .halt_f        (halt_f),
        .err_f         (err_f),
        .inst_mem_v    (inst_mem_v),
        .data_mem_in_v (data_mem_in_v)
    );

    always #5 clk = ~clk;

    // -- convenient probes --
    wire [31:0] pc = dut.u_scc.inst_mem_addr_v;
    wire [31:0] r0 = dut.u_scc.u_regs.u_register_file.regs[0];
    wire [31:0] r1 = dut.u_scc.u_regs.u_register_file.regs[1];
    wire [31:0] r2 = dut.u_scc.u_regs.u_register_file.regs[2];
    wire [31:0] r3 = dut.u_scc.u_regs.u_register_file.regs[3];
    wire [3:0]  nzcv = {dut.u_scc.flag_n, dut.u_scc.flag_z, dut.u_scc.flag_c, dut.u_scc.flag_v};
    wire [31:0] r2data = {dut.u_memory.mem[16'h100], dut.u_memory.mem[16'h101],
                          dut.u_memory.mem[16'h102], dut.u_memory.mem[16'h103]};

    // -- ASCII mnemonic for GTKWave (Data Format -> ASCII) --
    reg [8*24-1:0] instr_ascii;
    always @(*) begin
        case (pc)
            32'h00: instr_ascii = "MOV R2,#0";
            32'h04: instr_ascii = "MOV R0,#0 (start)";
            32'h08: instr_ascii = "MOV R1,#4";
            32'h0C: instr_ascii = "ADD R0,R0,#1 (inner)";
            32'h10: instr_ascii = "CMP R0,R1";
            32'h14: instr_ascii = "B.ne inner";
            32'h18: instr_ascii = "ADD R2,R2,#1";
            32'h1C: instr_ascii = "MOV R3,#0x100";
            32'h20: instr_ascii = "STOR R2,[R3]";
            32'h24: instr_ascii = "CMP R2,#2";
            32'h28: instr_ascii = "B.eq done";
            32'h2C: instr_ascii = "B start (predicted)";
            32'h30: instr_ascii = "HALT";
            default: instr_ascii = "???";
        endcase
    end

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

    // -- per-cycle trace + event counters, sampled just before each edge --
    integer cycles = 0;
    integer inner_adds = 0, bne_taken = 0, bne_fall = 0;
    integer b_seen = 0, b_skips = 0, b_bad = 0, stor_count = 0;
    reg     check_after_stor = 0;
    reg     check_after_b = 0;

    always @(negedge clk) if (!rst && !halt_f) begin
        $display("cyc %2d  PC=%02h  %08h  %-22s R0=%0d R1=%0d R2=%0d  NZCV=%b  R2DATA=%h",
                 cycles, pc, inst_mem_v, instr_ascii, r0, r1, r2, nzcv, r2data);
        cycles = cycles + 1;
        if (pc == 32'h0C) inner_adds = inner_adds + 1;
        if (pc == 32'h14) begin
            if (dut.u_scc.cond_taken) bne_taken = bne_taken + 1;
            else                      bne_fall  = bne_fall + 1;
        end
        // the B at 0x2C must never be the current instruction
        if (pc == 32'h2C) b_seen = b_seen + 1;
        // B.eq at 0x28 falling through: the look-ahead must see the B at 0x2C
        // on the prefetch port and redirect straight to its target, 0x04
        if (pc == 32'h28 && !dut.u_scc.cond_taken) begin
            b_skips = b_skips + 1;
            if (dut.u_scc.inst_mem2_addr_v !== 32'h2C || dut.inst_mem2_v !== 32'hC000FFD8 ||
                !dut.u_scc.u_if.predict_taken || dut.u_scc.u_if.branch_target !== 32'h04)
                b_bad = b_bad + 1;
            check_after_b = 1;
        end
        if (pc == 32'h20) begin
            stor_count = stor_count + 1;
            check_after_stor = 1;
        end
    end

    // one cycle after the B: PC must already be at the jump target
    always @(posedge clk) if (check_after_b) begin
        #1;
        check("PC after B.eq (B skipped)", pc, 32'h04);
        check_after_b = 0;
    end

    // one cycle after each STOR: R2DATA must hold the pass number
    always @(posedge clk) if (check_after_stor) begin
        #1;
        check("R2DATA after STOR", r2data, stor_count);
        check_after_stor = 0;
    end

    initial begin
        $dumpfile("cp3_loop_dump.vcd");
        $dumpvars(0, cp3_loop_tb);

        #1;
        check("R2DATA before run (FCB)", r2data, 32'h12345678);

        // -- (3) reset held for exactly 3 clocks --
        repeat (3) @(posedge clk);
        #1;   // release reset just AFTER the edge, never on it (race: PC vs register file)
        check("PC still 0 during reset", pc, 32'h0);
        rst = 1'b0;

        // -- run until HALT (timeout guards against a runaway loop) --
        fork : run
            begin
                wait (halt_f === 1'b1);
                disable run;
            end
            begin
                repeat (200) @(posedge clk);
                $display("FAIL: timeout -- no HALT within 200 cycles");
                fails = fails + 1;
                disable run;
            end
        join
        #1;

        $display(" ");
        $display("-- final state at HALT --");
        check("halt_f", halt_f, 1'b1);
        check("PC at HALT", pc, 32'h30);
        check("R2", r2, 32'd2);
        check("R2DATA (mem[0x100])", r2data, 32'h00000002);
        check("instructions before HALT", cycles, 39);
        check("inner ADD executions", inner_adds, 8);
        check("B.ne taken (flags Z=0)", bne_taken, 6);
        check("B.ne fall-through (flags Z=1)", bne_fall, 2);
        check("STOR executions", stor_count, 2);
        check("B@0x2C fetched as current", b_seen, 0);
        check("look-ahead skips of the B", b_skips, 1);
        check("look-ahead prediction wrong", b_bad, 0);
        check("err_f (01 = HALT)", err_f, 2'b01);

        // HALT must hold: PC parked, nothing changes
        repeat (3) @(posedge clk);
        #1;
        check("PC still parked on HALT", pc, 32'h30);
        check("R2DATA unchanged after HALT", r2data, 32'h00000002);

        $display(" ");
        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
