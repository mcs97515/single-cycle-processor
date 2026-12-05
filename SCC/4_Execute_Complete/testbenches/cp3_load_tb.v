`timescale 1ns/1ns
//
// CP3 LOAD / write-back / clk_en integration test on the full scc_f26_top.
//
// Program: cp3_load.asm (make asm ASM=testbenches/cp3_load.asm):
//   0x00 MOV  R1, #0x200        0x10 LOAD R4, R1, #0x4
//   0x04 LOAD R2, R1            0x14 ADD  R5, R5, #1   <- paused here
//   0x08 ADD  R3, R2, #1        0x18 HALT
//   0x0C STOR R3, R1, #0x4      <- paused here
//   0x200 DATA: 0x0000CAFE, 0x00000000
//
// Checks:
//   - LOAD write-back (register and offset forms): R2 = CAFE, R4 = CAFF
//   - store through an offset: mem[0x204] = CAFF (matches make emu MEM=cp3_load)
//   - clk_en = 0 for 3 cycles on the STOR: PC holds and data_mem_wr_en stays
//     low (commit_gate) the whole pause
//   - clk_en = 0 for 3 cycles on ADD R5,R5,#1: PC holds, R5 stays 0 during
//     the pause, and the ADD executes exactly once afterward (R5 = 1)

module cp3_load_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire halt_f;
    wire [1:0] err_f;
    wire [31:0] inst_mem_v;
    wire [31:0] data_mem_in_v;

    scc_f26_top #(.MEM_FILE("cp3_load.mem")) dut (
        .clk           (clk),
        .clk_en        (clk_en),
        .rst           (rst),
        .halt_f        (halt_f),
        .err_f         (err_f),
        .inst_mem_v    (inst_mem_v),
        .data_mem_in_v (data_mem_in_v)
    );

    always #5 clk = ~clk;

    wire [31:0] pc = dut.u_scc.inst_mem_addr_v;
    wire [31:0] r2 = dut.u_scc.u_regs.u_register_file.regs[2];
    wire [31:0] r3 = dut.u_scc.u_regs.u_register_file.regs[3];
    wire [31:0] r4 = dut.u_scc.u_regs.u_register_file.regs[4];
    wire [31:0] r5 = dut.u_scc.u_regs.u_register_file.regs[5];
    wire [31:0] mem204 = {dut.u_memory.mem[16'h204], dut.u_memory.mem[16'h205],
                          dut.u_memory.mem[16'h206], dut.u_memory.mem[16'h207]};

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

    // hold clk_en low for 3 rising edges while sitting on `addr`
    task pause_at;
        input [31:0] addr;
        integer k;
        begin
            wait (pc == addr);
            @(negedge clk);
            clk_en = 1'b0;
            for (k = 0; k < 3; k = k + 1) begin
                @(posedge clk); #1;
                check("PC held while clk_en=0", pc, addr);
                if (addr == 32'h0C)
                    check("no mem write while paused", dut.data_mem_wr_en, 1'b0);
                if (addr == 32'h14)
                    check("R5 unchanged while paused", r5, 32'h0);
            end
            @(negedge clk);
            clk_en = 1'b1;
        end
    endtask

    initial begin
        $dumpfile("cp3_load_dump.vcd");
        $dumpvars(0, cp3_load_tb);

        repeat (3) @(posedge clk);
        #1;   // release reset just AFTER the edge, never on it (race: PC vs register file)
        rst = 1'b0;

        // while on LOAD R2,R1 (before any pause): memory read path is live
        wait (pc == 32'h04); #1;
        check("LOAD addr = R1 + 0", dut.data_mem_addr_v, 32'h200);
        check("data_mem_rd_en on LOAD", dut.data_mem_rd_en, 1'b1);
        check("data_mem_in_v", data_mem_in_v, 32'h0000CAFE);

        pause_at(32'h0C);   // STOR R3, R1, #4
        pause_at(32'h14);   // ADD R5, R5, #1

        fork : run
            begin wait (halt_f === 1'b1); disable run; end
            begin
                repeat (100) @(posedge clk);
                $display("FAIL: timeout -- no HALT"); fails = fails + 1;
                disable run;
            end
        join
        #1;

        $display("-- final state at HALT --");
        check("PC at HALT", pc, 32'h18);
        check("R2 (LOAD reg form)", r2, 32'h0000CAFE);
        check("R3", r3, 32'h0000CAFF);
        check("R4 (LOAD offset form)", r4, 32'h0000CAFF);
        check("R5 (paused ADD ran once)", r5, 32'h1);
        check("mem[0x204] (STOR offset)", mem204, 32'h0000CAFF);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
