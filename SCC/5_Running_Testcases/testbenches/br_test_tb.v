`timescale 1ns/1ns
//
// BR testbench: runs br_test.asm on the full scc_f26_top and self-checks it.
// Assemble first: make asm ASM=testbenches/br_test.asm
//
// BR jumps to Rd + imm. Rd is read on register read port 2, and steer_branch
// gives BR priority over a look-ahead B at PC+4. Address map (br_test.lst):
//   0x00 MOV R1, #0          0x28 BR  R6, #-8  (-> 0x4C)
//   0x04 MOV R5, #0x10       0x2C-0x3C B bad
//   0x08 MOV R4, #0x40       0x40 ADD R2, R2, #1 (func)
//   0x0C BR  R4  (call)      0x44 BR  R5       (return)
//   0x10 ADD R1, R1, #1      0x48 B   bad
//   0x14 MOV R5, #0x20       0x4C HALT          (done)
//   0x18 BR  R4  (call)      0x50 MOV R1, #0xBAD (bad)
//   0x1C B   bad             0x54 HALT
//   0x20 ADD R1, R1, #0x10
//   0x24 MOV R6, #0x54
//
// Checks: the exact PC sequence (every BR target, and no cycle lost on a
// BR), the final registers, and that a BR never writes a register or memory.

module br_test_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire halt_f;
    wire [1:0] err_f;
    wire [31:0] inst_mem_v;
    wire [31:0] data_mem_in_v;

    scc_f26_top #(.MEM_FILE("br_test.mem")) dut (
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
    wire [31:0] r1 = dut.u_scc.u_regs.u_register_file.regs[1];
    wire [31:0] r2 = dut.u_scc.u_regs.u_register_file.regs[2];
    wire [31:0] r4 = dut.u_scc.u_regs.u_register_file.regs[4];
    wire [31:0] r5 = dut.u_scc.u_regs.u_register_file.regs[5];
    wire [31:0] r6 = dut.u_scc.u_regs.u_register_file.regs[6];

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

    // expected PC of every instruction up to and including HALT
    localparam N = 15;
    reg [31:0] expect_pc [0:N-1];
    initial begin
        expect_pc[0]  = 32'h00; expect_pc[1]  = 32'h04; expect_pc[2]  = 32'h08;
        expect_pc[3]  = 32'h0C; expect_pc[4]  = 32'h40; expect_pc[5]  = 32'h44;
        expect_pc[6]  = 32'h10; expect_pc[7]  = 32'h14; expect_pc[8]  = 32'h18;
        expect_pc[9]  = 32'h40; expect_pc[10] = 32'h44; expect_pc[11] = 32'h20;
        expect_pc[12] = 32'h24; expect_pc[13] = 32'h28; expect_pc[14] = 32'h4C;
    end

    integer cycles = 0, pc_bad = 0, br_count = 0, br_writes = 0;

    always @(negedge clk) if (!rst && !halt_f) begin
        $display("cyc %2d  PC=%02h  %08h  R1=%h R2=%0d R5=%h R6=%h",
                 cycles, pc, inst_mem_v, r1, r2, r5, r6);
        if (cycles < N && pc !== expect_pc[cycles]) begin
            $display("FAIL: cycle %0d PC expected %h got %h", cycles, expect_pc[cycles], pc);
            pc_bad = pc_bad + 1;
        end
        if (inst_mem_v[31:25] == 7'b1100010) begin
            br_count = br_count + 1;
            if (dut.u_scc.wb_reg_write || dut.u_scc.data_mem_wr_en)
                br_writes = br_writes + 1;
        end
        cycles = cycles + 1;
    end

    initial begin
        $dumpfile("br_test_dump.vcd");
        $dumpvars(0, br_test_tb);

        repeat (3) @(posedge clk);
        #1;
        rst = 1'b0;

        fork : run
            begin
                wait (halt_f === 1'b1);
                disable run;
            end
            begin
                repeat (100) @(posedge clk);
                $display("FAIL: timeout -- no HALT within 100 cycles");
                fails = fails + 1;
                disable run;
            end
        join
        #1;

        $display(" ");
        $display("-- final state at HALT --");
        check("PC at HALT", pc, 32'h4C);
        check("R1 (0xBAD = took a wrong branch)", r1, 32'h11);
        check("R2 (func calls)", r2, 32'd2);
        check("R4", r4, 32'h40);
        check("R5", r5, 32'h20);
        check("R6", r6, 32'h54);
        check("instructions before HALT", cycles, N - 1);
        check("PC sequence mismatches", pc_bad, 0);
        check("BRs executed", br_count, 5);
        check("BRs that wrote reg or mem", br_writes, 0);
        check("err_f (01 = HALT)", err_f, 2'b01);

        $display(" ");
        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
