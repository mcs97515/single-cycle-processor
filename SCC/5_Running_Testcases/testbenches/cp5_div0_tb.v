`timescale 1ns/1ns
//
// CP5 testbench: divide by zero (ISA F2026.3).
//
// Build:  make ucode
//         make asm ASM=testbenches/cp5_div0.asm
//         make asm ASM=testbenches/cp5_div0_imm.asm
//         make run TB=cp5_div0_tb
//
// Two copies of scc_f26_top run side by side:
//   dut_reg runs cp5_div0.mem,     DIV  R5, R0, R1 with R1 = 0 (at 0x20)
//   dut_imm runs cp5_div0_imm.mem, DIVS R5, R0, #0             (at 0x1C)
// For each one:
//   1. err_f reaches 2'b10 and halt_f stays 0 (an error, not a HALT)
//   2. the PC stays on the DIV word, and the microcode never starts
//   3. nothing is written: Rd (R5), R12, the NZCV flags, and memory 0x804,
//      which the STOR after the divide would have written (it stays x, the
//      memory model's value for a byte nothing has loaded or written)
//   4. 200 cycles later all of that is still true, with err_f still 2'b10
//   5. err_f was never 2'b10 before the divide (no false error)

module cp5_div0_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire        halt_reg, halt_imm;
    wire [1:0]  err_reg, err_imm;
    wire [31:0] inst_reg, inst_imm, data_reg, data_imm;

    scc_f26_top #(.MEM_FILE("cp5_div0.mem")) dut_reg (
        .clk           (clk),
        .clk_en        (clk_en),
        .rst           (rst),
        .halt_f        (halt_reg),
        .err_f         (err_reg),
        .inst_mem_v    (inst_reg),
        .data_mem_in_v (data_reg)
    );

    scc_f26_top #(.MEM_FILE("cp5_div0_imm.mem")) dut_imm (
        .clk           (clk),
        .clk_en        (clk_en),
        .rst           (rst),
        .halt_f        (halt_imm),
        .err_f         (err_imm),
        .inst_mem_v    (inst_imm),
        .data_mem_in_v (data_imm)
    );

    always #5 clk = ~clk;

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

    // Watch both cores on every falling edge: did the microcode ever run, and
    // was err_f ever 2'b10 before the PC reached the DIV?
    integer ran_reg = 0, ran_imm = 0, early_reg = 0, early_imm = 0;
    always @(negedge clk) if (!rst) begin
        if (dut_reg.u_scc.ucode_running) ran_reg = ran_reg + 1;
        if (dut_imm.u_scc.ucode_running) ran_imm = ran_imm + 1;
        if (err_reg === 2'b10 && dut_reg.u_scc.inst_mem_addr_v !== 32'h20) early_reg = early_reg + 1;
        if (err_imm === 2'b10 && dut_imm.u_scc.inst_mem_addr_v !== 32'h1C) early_imm = early_imm + 1;
    end

    function [31:0] word_reg;
        input [15:0] addr;
        word_reg = {dut_reg.u_memory.mem[addr], dut_reg.u_memory.mem[addr + 16'd1],
                    dut_reg.u_memory.mem[addr + 16'd2], dut_reg.u_memory.mem[addr + 16'd3]};
    endfunction

    function [31:0] word_imm;
        input [15:0] addr;
        word_imm = {dut_imm.u_memory.mem[addr], dut_imm.u_memory.mem[addr + 16'd1],
                    dut_imm.u_memory.mem[addr + 16'd2], dut_imm.u_memory.mem[addr + 16'd3]};
    endfunction

    task check_reg;
        input [255:0] when;
        begin
            $display("-- DIV R5, R0, R1 (R1 = 0), %0s --", when);
            check("err_f (10 = ERROR)",   err_reg, 2'b10);
            check("halt_f",               halt_reg, 1'b0);
            check("PC on the DIV",        dut_reg.u_scc.inst_mem_addr_v, 32'h20);
            check("word at PC is the DIV", inst_reg, 32'h6EA02000);
            check("Rd (R5) unchanged",    dut_reg.u_scc.u_regs.u_register_file.regs[5], 32'h1234);
            check("R12 unchanged",        dut_reg.u_scc.u_regs.u_register_file.regs[12], 32'hC12C12C1);
            check("NZCV unchanged",       {dut_reg.u_scc.u_regs.u_flags_register.pn, dut_reg.u_scc.u_regs.u_flags_register.pz,
                                           dut_reg.u_scc.u_regs.u_flags_register.pc, dut_reg.u_scc.u_regs.u_flags_register.pv}, 4'b1000);
            check("marker at 0x800",      word_reg(16'h800), 32'h1234);
            check("0x804 never written (x)", word_reg(16'h804), 32'hxxxxxxxx);
        end
    endtask

    task check_imm;
        input [255:0] when;
        begin
            $display("-- DIVS R5, R0, #0, %0s --", when);
            check("err_f (10 = ERROR)",   err_imm, 2'b10);
            check("halt_f",               halt_imm, 1'b0);
            check("PC on the DIVS",       dut_imm.u_scc.inst_mem_addr_v, 32'h1C);
            check("word at PC is the DIVS", inst_imm, 32'h3EA00000);
            check("Rd (R5) unchanged",    dut_imm.u_scc.u_regs.u_register_file.regs[5], 32'h1234);
            check("R12 unchanged",        dut_imm.u_scc.u_regs.u_register_file.regs[12], 32'hC12C12C1);
            check("NZCV unchanged",       {dut_imm.u_scc.u_regs.u_flags_register.pn, dut_imm.u_scc.u_regs.u_flags_register.pz,
                                           dut_imm.u_scc.u_regs.u_flags_register.pc, dut_imm.u_scc.u_regs.u_flags_register.pv}, 4'b1000);
            check("marker at 0x800",      word_imm(16'h800), 32'h1234);
            check("0x804 never written (x)", word_imm(16'h804), 32'hxxxxxxxx);
        end
    endtask

    initial begin
        $dumpfile("cp5_div0_dump.vcd");
        $dumpvars(0, cp5_div0_tb);

        repeat (3) @(posedge clk);
        #1;   // release reset just after the edge, never on it
        rst = 1'b0;

        // Wait until both report an error or a halt, sampling after the
        // falling edge, as the class testbench does.
        fork : run
            begin
                @(negedge clk);
                while (!((err_reg === 2'b10 || halt_reg === 1'b1) &&
                         (err_imm === 2'b10 || halt_imm === 1'b1)))
                    @(negedge clk);
                disable run;
            end
            begin
                repeat (1000) @(posedge clk);
                $display("FAIL: timeout, err_f never reached 2'b10 (err_reg=%b err_imm=%b)", err_reg, err_imm);
                fails = fails + 1;
                disable run;
            end
        join

        check_reg("when the error is reported");
        check_imm("when the error is reported");

        repeat (200) @(negedge clk);
        check_reg("200 cycles later");
        check_imm("200 cycles later");

        check("DIV: microcode cycles",           ran_reg, 0);
        check("DIVS: microcode cycles",          ran_imm, 0);
        check("DIV: err_f 10 before the DIV",    early_reg, 0);
        check("DIVS: err_f 10 before the DIVS",  early_imm, 0);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
