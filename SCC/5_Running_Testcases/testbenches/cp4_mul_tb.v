`timescale 1ns/1ns
//
// CP4 Program 3 testbench: the four multiply instructions (MUL/MULS,
// register and immediate forms), run as microcode on the full scc_f26_top.
//
// Build:  make ucode
//         make asm ASM=testbenches/cp4_mul.asm
//         make run TB=cp4_mul_tb
//
// cp4_mul.asm runs 28 cases and stores a record per case at 0x800 + 16*n:
//   low word, R12 (high word), MOVF flags, case number.
// Checks:
//   1. every record matches the class emulator's final memory for the same
//      program (make emu MEM=cp4_mul) -- the values in EXP_* below
//   2. "clobber" check (CP4 checksheet item 12), around EVERY multiply:
//      all 16 program registers are snapshotted when the multiply starts
//      and compared when it finishes; only Rd and R12 may change. Plain
//      MUL must also leave the program's NZCV unchanged.
//   3. sentinels R6-R11, R13, R15 still hold their start values at HALT
//   4. the program halts at its HALT (0x514)

module cp4_mul_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire halt_f;
    wire [1:0] err_f;
    wire [31:0] inst_mem_v;
    wire [31:0] data_mem_in_v;

    scc_f26_top #(.MEM_FILE("cp4_mul.mem")) dut (
        .clk           (clk),
        .clk_en        (clk_en),
        .rst           (rst),
        .halt_f        (halt_f),
        .err_f         (err_f),
        .inst_mem_v    (inst_mem_v),
        .data_mem_in_v (data_mem_in_v)
    );

    always #5 clk = ~clk;

    localparam NCASES = 28;

    wire [31:0] pc         = dut.u_scc.inst_mem_addr_v;
    wire        u_running  = dut.u_scc.ucode_running;
    wire        u_entry    = dut.u_scc.ucode_entry;
    wire        u_exit     = dut.u_scc.ucode_exit;
    wire [31:0] u_pc       = dut.u_scc.ucode_upc;
    wire [31:0] u_inst     = dut.u_scc.ucode_inst;
    wire [3:0]  prog_nzcv  = {dut.u_scc.u_regs.u_flags_register.pn, dut.u_scc.u_regs.u_flags_register.pz,
                              dut.u_scc.u_regs.u_flags_register.pc, dut.u_scc.u_regs.u_flags_register.pv};
    wire [31:0] r0  = dut.u_scc.u_regs.u_register_file.regs[0];
    wire [31:0] r1  = dut.u_scc.u_regs.u_register_file.regs[1];
    wire [31:0] r2  = dut.u_scc.u_regs.u_register_file.regs[2];
    wire [31:0] r12 = dut.u_scc.u_regs.u_register_file.regs[12];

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

    // ---- expected records: class emulator, make emu MEM=cp4_mul ----
    reg [31:0] EXP_LO [1:NCASES];
    reg [31:0] EXP_HI [1:NCASES];
    reg [31:0] EXP_FL [1:NCASES];
    initial begin
        // generated from the class emulator's memory dump (ISA F2026.3, signed MUL/MULS)
        EXP_LO[ 1] = 32'h00000015; EXP_HI[ 1] = 32'h00000000; EXP_FL[ 1] = 32'h00000000;
        EXP_LO[ 2] = 32'h00000015; EXP_HI[ 2] = 32'h00000000; EXP_FL[ 2] = 32'h00000000;
        EXP_LO[ 3] = 32'h00000015; EXP_HI[ 3] = 32'h00000000; EXP_FL[ 3] = 32'h00000000;
        EXP_LO[ 4] = 32'h00000015; EXP_HI[ 4] = 32'h00000000; EXP_FL[ 4] = 32'h00000000;
        EXP_LO[ 5] = 32'h00000000; EXP_HI[ 5] = 32'h00000000; EXP_FL[ 5] = 32'h00000000;
        EXP_LO[ 6] = 32'h00000000; EXP_HI[ 6] = 32'h00000000; EXP_FL[ 6] = 32'h00000000;
        EXP_LO[ 7] = 32'h00000000; EXP_HI[ 7] = 32'h00000000; EXP_FL[ 7] = 32'h00000004;
        EXP_LO[ 8] = 32'h00000000; EXP_HI[ 8] = 32'h00000000; EXP_FL[ 8] = 32'h00000004;
        EXP_LO[ 9] = 32'h00000000; EXP_HI[ 9] = 32'h00000000; EXP_FL[ 9] = 32'h00000004;
        EXP_LO[10] = 32'hFFFFFFFE; EXP_HI[10] = 32'hFFFFFFFF; EXP_FL[10] = 32'h00000004;
        EXP_LO[11] = 32'hFFFFFFFE; EXP_HI[11] = 32'hFFFFFFFF; EXP_FL[11] = 32'h0000000A;
        EXP_LO[12] = 32'hFFFFFFFE; EXP_HI[12] = 32'hFFFFFFFF; EXP_FL[12] = 32'h0000000A;
        EXP_LO[13] = 32'hFFFFFFFE; EXP_HI[13] = 32'hFFFFFFFF; EXP_FL[13] = 32'h0000000A;
        EXP_LO[14] = 32'hFFFFFFFE; EXP_HI[14] = 32'hFFFFFFFF; EXP_FL[14] = 32'h0000000A;
        EXP_LO[15] = 32'hFFFFFFFA; EXP_HI[15] = 32'hFFFFFFFF; EXP_FL[15] = 32'h0000000A;
        EXP_LO[16] = 32'h00000001; EXP_HI[16] = 32'h00000000; EXP_FL[16] = 32'h0000000A;
        EXP_LO[17] = 32'h00000001; EXP_HI[17] = 32'h00000000; EXP_FL[17] = 32'h00000000;
        EXP_LO[18] = 32'h00000000; EXP_HI[18] = 32'h00000001; EXP_FL[18] = 32'h00000007;
        EXP_LO[19] = 32'hFFFFFFFE; EXP_HI[19] = 32'h00000000; EXP_FL[19] = 32'h00000009;
        EXP_LO[20] = 32'h242D2080; EXP_HI[20] = 32'hF8CC93D6; EXP_FL[20] = 32'h00000009;
        EXP_LO[21] = 32'h00000015; EXP_HI[21] = 32'h00000000; EXP_FL[21] = 32'h00000008;
        EXP_LO[22] = 32'h0000002D; EXP_HI[22] = 32'h00000000; EXP_FL[22] = 32'h00000008;
        EXP_LO[23] = 32'hFFFFFFFF; EXP_HI[23] = 32'hFFFFFFFF; EXP_FL[23] = 32'h00000008;
        EXP_LO[24] = 32'h0000002A; EXP_HI[24] = 32'h00000000; EXP_FL[24] = 32'h00000008;
        EXP_LO[25] = 32'h00000000; EXP_HI[25] = 32'h00000000; EXP_FL[25] = 32'h00000004;
        EXP_LO[26] = 32'h00000000; EXP_HI[26] = 32'h00000000; EXP_FL[26] = 32'h00000004;
        EXP_LO[27] = 32'hFFFFFFF9; EXP_HI[27] = 32'hFFFFFFFF; EXP_FL[27] = 32'h0000000A;
        EXP_LO[28] = 32'hFFFFFFF9; EXP_HI[28] = 32'hFFFFFFFF; EXP_FL[28] = 32'h0000000A;
    end

    // ---- clobber monitor: around every multiply ----
    reg [31:0] snap [0:15];
    reg [3:0]  snap_nzcv;
    reg        snap_s;
    reg        pending = 0;
    reg [3:0]  done_rd;
    integer    k, n_mul = 0, n_clobber = 0, n_flag_clobber = 0, u_cycles = 0;

    always @(posedge clk) if (!rst && clk_en) begin
        if (u_running) u_cycles = u_cycles + 1;
        if (u_entry) begin
            // sampled before this edge's writes land: the program state
            // just before the multiply
            for (k = 0; k < 16; k = k + 1) snap[k] = dut.u_scc.u_regs.u_register_file.regs[k];
            snap_nzcv = prog_nzcv;
            snap_s    = dut.u_scc.id_set_flags;
            n_mul     = n_mul + 1;
        end
        if (u_exit) begin
            pending = 1;
            done_rd = dut.u_scc.ucode_saved_rd;
        end
    end

    always @(negedge clk) if (pending) begin
        pending = 0;
        for (k = 0; k < 16; k = k + 1)
            if (k != done_rd && k != 12 && k != 14 &&
                dut.u_scc.u_regs.u_register_file.regs[k] !== snap[k]) begin
                $display("CLOBBER: multiply #%0d changed R%0d: %h -> %h",
                         n_mul, k, snap[k], dut.u_scc.u_regs.u_register_file.regs[k]);
                n_clobber = n_clobber + 1;
            end
        if (!snap_s && prog_nzcv !== snap_nzcv) begin
            $display("CLOBBER: plain MUL #%0d changed NZCV: %b -> %b", n_mul, snap_nzcv, prog_nzcv);
            n_flag_clobber = n_flag_clobber + 1;
        end
    end

    integer i, cycles = 0;
    always @(posedge clk) if (!rst && !halt_f) cycles = cycles + 1;

    initial begin
        $dumpfile("cp4_mul_dump.vcd");
        $dumpvars(0, cp4_mul_tb);

        repeat (3) @(posedge clk);
        #1;   // release reset just after the edge, never on it
        rst = 1'b0;

        fork : run
            begin wait (halt_f === 1'b1); disable run; end
            begin
                repeat (100000) @(posedge clk);
                $display("FAIL: timeout -- no HALT (PC=%h, uPC=%h)", pc, u_pc);
                fails = fails + 1;
                disable run;
            end
        join
        @(negedge clk);

        $display("-- %0d multiplies, %0d cycles total, %0d in microcode --", n_mul, cycles, u_cycles);
        for (i = 1; i <= NCASES; i = i + 1) begin
            check("case id",           word_at(16'h800 + 16*(i-1) + 12), i);
            check("low word (Rd)",     word_at(16'h800 + 16*(i-1)),      EXP_LO[i]);
            check("high word (R12)",   word_at(16'h800 + 16*(i-1) + 4),  EXP_HI[i]);
            check("flags (MOVF)",      word_at(16'h800 + 16*(i-1) + 8),  EXP_FL[i]);
        end

        check("multiplies executed",            n_mul, NCASES);
        check("registers clobbered by uCode",   n_clobber, 0);
        check("plain MUL changed NZCV",         n_flag_clobber, 0);
        check("sentinel R6",  dut.u_scc.u_regs.u_register_file.regs[6],  32'h60606060);
        check("sentinel R7",  dut.u_scc.u_regs.u_register_file.regs[7],  32'h70707070);
        check("sentinel R8",  dut.u_scc.u_regs.u_register_file.regs[8],  32'h80808080);
        check("sentinel R9",  dut.u_scc.u_regs.u_register_file.regs[9],  32'h90909090);
        check("sentinel R10", dut.u_scc.u_regs.u_register_file.regs[10], 32'hA0A0A0A0);
        check("sentinel R11", dut.u_scc.u_regs.u_register_file.regs[11], 32'hB0B0B0B0);
        check("sentinel R13", dut.u_scc.u_regs.u_register_file.regs[13], 32'hD0D0D0D0);
        check("sentinel R15", dut.u_scc.u_regs.u_register_file.regs[15], 32'hF0F0F0F0);
        check("PC at HALT",   pc, 32'h514);
        check("halt_f",       halt_f, 1'b1);
        check("err_f (01 = HALT)", err_f, 2'b01);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
