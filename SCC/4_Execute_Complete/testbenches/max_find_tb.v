`timescale 1ns/1ns
//
// CP4 second program: max_find.asm (find the max, its index, the min and the
// sum of a signed array) on the full scc_f26_top, self-checked.
//
// Build:  make asm ASM=testbenches/max_find.asm   then   make run TB=max_find_tb
//
// Array at 0x400: 23 -5 42 8 -31 99 0 15 -2 61
// Results at 0x800 (class emulator, make emu MEM=max_find):
//   max = 99, index of max = 5, min = -31, sum = 210
//
// Checks:
//   - the four results match the class emulator's final memory
//   - independently of the emulator: max/index/min/sum recomputed here from
//     the array as loaded, and the array itself is left unchanged
//   - the program halts at its HALT (0x74), PC parked there afterwards
//
// Waveform: i, a[i], max, max index, min and sum (from the register file) show
// the loop walking the array; max steps 23 -> 42 -> 99.

module max_find_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire halt_f;
    wire [1:0] err_f;
    wire [31:0] inst_mem_v;
    wire [31:0] data_mem_in_v;

    scc_f26_top #(.MEM_FILE("max_find.mem")) dut (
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

    // loop state, straight from the program's registers, for GTKWave
    wire [31:0] i_idx   = dut.u_scc.u_regs.u_register_file.regs[7];
    wire [31:0] a_i     = dut.u_scc.u_regs.u_register_file.regs[8];
    wire [31:0] max     = dut.u_scc.u_regs.u_register_file.regs[3];
    wire [31:0] max_idx = dut.u_scc.u_regs.u_register_file.regs[6];
    wire [31:0] min     = dut.u_scc.u_regs.u_register_file.regs[4];
    wire [31:0] sum     = dut.u_scc.u_regs.u_register_file.regs[5];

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
                $display("FAIL: %0s expected %0d (0x%h) got %0d (0x%h)", name,
                         $signed(expected), expected, $signed(actual), actual);
                fails = fails + 1;
            end else begin
                $display("PASS: %0s = %0d (0x%h)", name, $signed(actual), actual);
                passes = passes + 1;
            end
        end
    endtask

    integer k, cycles = 0, same;
    reg signed [31:0] orig [0:9];
    reg signed [31:0] ref_max, ref_min, ref_sum;
    reg [31:0] ref_idx;

    always @(posedge clk) if (!rst && !halt_f) cycles = cycles + 1;

    initial begin
        $dumpfile("max_find_dump.vcd");
        $dumpvars(0, max_find_tb);

        #1;
        for (k = 0; k < 10; k = k + 1) orig[k] = word_at(16'h400 + 4*k);
        check("a[0] loaded from .mem", orig[0], 23);

        // reference results, computed here from the array as loaded
        ref_max = orig[0]; ref_min = orig[0]; ref_sum = orig[0]; ref_idx = 0;
        for (k = 1; k < 10; k = k + 1) begin
            ref_sum = ref_sum + orig[k];
            if (orig[k] > ref_max) begin ref_max = orig[k]; ref_idx = k; end
            if (orig[k] < ref_min) ref_min = orig[k];
        end

        repeat (3) @(posedge clk);
        #1;   // release reset just after the edge, never on it
        rst = 1'b0;

        fork : run
            begin wait (halt_f === 1'b1); disable run; end
            begin
                repeat (2000) @(posedge clk);
                $display("FAIL: timeout -- no HALT within 2000 cycles (PC=%h)", pc);
                fails = fails + 1;
                disable run;
            end
        join
        #1;

        $display("-- final state at HALT (%0d cycles) --", cycles);
        check("PC at HALT (0x74)", pc, 32'h74);

        // class emulator's final memory at 0x800-0x80C
        check("max vs emulator",          word_at(16'h800), 32'd99);
        check("index of max vs emulator", word_at(16'h804), 32'd5);
        check("min vs emulator",          word_at(16'h808), -32'sd31);
        check("sum vs emulator",          word_at(16'h80C), 32'd210);

        // the same results, recomputed from the array
        check("max vs recomputed",          word_at(16'h800), ref_max);
        check("index of max vs recomputed", word_at(16'h804), ref_idx);
        check("min vs recomputed",          word_at(16'h808), ref_min);
        check("sum vs recomputed",          word_at(16'h80C), ref_sum);

        same = 1;
        for (k = 0; k < 10; k = k + 1)
            if (word_at(16'h400 + 4*k) !== orig[k]) same = 0;
        check("array unchanged", same, 1);

        repeat (3) @(posedge clk);
        #1;
        check("PC still parked on HALT", pc, 32'h74);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
