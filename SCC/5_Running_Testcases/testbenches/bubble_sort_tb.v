`timescale 1ns/1ns
//
// CP4 primary testcase: the class bubble sort (testbenches/bubble_sort.asm,
// copied unchanged from the class repo's Emulator/examples/bubble_sort.asm)
// on the full scc_f26_top, self-checked.
//
// Build:  make asm ASM=testbenches/bubble_sort.asm   then   make run TB=bubble_sort_tb
//
// The program sorts the 10 words at 0x400-0x424 in place:
//   initial: 5 3 7 1 4 9 6 8 2 10   final (class emulator): 1 2 3 4 5 6 7 8 9 10
//
// Checks:
//   - the array matches the class emulator's final memory (make emu MEM=bubble_sort)
//   - independently of the emulator: the result is in ascending order and is
//     a permutation of the original values (nothing lost or duplicated)
//   - the program halts at its HALT (0x68), PC parked there afterwards

module bubble_sort_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire halt_f;
    wire [1:0] err_f;
    wire [31:0] inst_mem_v;
    wire [31:0] data_mem_in_v;

    scc_f26_top #(.MEM_FILE("bubble_sort.mem")) dut (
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

    function [31:0] word_at;
        input [15:0] addr;
        word_at = {dut.u_memory.mem[addr], dut.u_memory.mem[addr + 16'd1],
                   dut.u_memory.mem[addr + 16'd2], dut.u_memory.mem[addr + 16'd3]};
    endfunction

    // one element per waveform signal, for GTKWave. Sampled every falling
    // edge (after the rising-edge STOR lands): a continuous assign through
    // word_at() would only evaluate once, since its arguments never change.
    reg [31:0] a0, a1, a2, a3, a4, a5, a6, a7, a8, a9;
    always @(negedge clk) begin
        a0 = word_at(16'h400); a1 = word_at(16'h404); a2 = word_at(16'h408);
        a3 = word_at(16'h40C); a4 = word_at(16'h410); a5 = word_at(16'h414);
        a6 = word_at(16'h418); a7 = word_at(16'h41C); a8 = word_at(16'h420);
        a9 = word_at(16'h424);
    end

    integer passes = 0, fails = 0;
    task check;
        input [255:0] name;
        input [31:0] actual;
        input [31:0] expected;
        begin
            if (actual !== expected) begin
                $display("FAIL: %0s expected %0d (0x%h) got %0d (0x%h)", name, expected, expected, actual, actual);
                fails = fails + 1;
            end else begin
                $display("PASS: %0s = %0d (0x%h)", name, actual, actual);
                passes = passes + 1;
            end
        end
    endtask

    integer i, cycles = 0, sorted, orig_sum, after_sum;
    reg [31:0] orig [0:9];
    reg [31:0] expected [0:9];

    always @(posedge clk) if (!rst && !halt_f) cycles = cycles + 1;

    initial begin
        $dumpfile("bubble_sort_dump.vcd");
        $dumpvars(0, bubble_sort_tb);

        // class emulator's final memory at 0x400-0x424
        expected[0] = 1; expected[1] = 2; expected[2] = 3; expected[3] = 4; expected[4] = 5;
        expected[5] = 6; expected[6] = 7; expected[7] = 8; expected[8] = 9; expected[9] = 10;

        #1;
        orig_sum = 0;
        for (i = 0; i < 10; i = i + 1) begin
            orig[i] = word_at(16'h400 + 4*i);
            orig_sum = orig_sum + orig[i];
        end
        check("unsorted a[0] loaded from .mem", orig[0], 5);

        repeat (3) @(posedge clk);
        #1;   // release reset just after the edge, never on it
        rst = 1'b0;

        fork : run
            begin wait (halt_f === 1'b1); disable run; end
            begin
                repeat (5000) @(posedge clk);
                $display("FAIL: timeout -- no HALT within 5000 cycles (PC=%h)", pc);
                fails = fails + 1;
                disable run;
            end
        join
        #1;

        $display("-- final state at HALT (%0d cycles) --", cycles);
        check("PC at HALT (0x68)", pc, 32'h68);

        for (i = 0; i < 10; i = i + 1)
            check("a[i] vs emulator", word_at(16'h400 + 4*i), expected[i]);

        sorted = 1; after_sum = 0;
        for (i = 0; i < 10; i = i + 1) begin
            after_sum = after_sum + word_at(16'h400 + 4*i);
            if (i > 0 && word_at(16'h400 + 4*i) < word_at(16'h400 + 4*(i-1))) sorted = 0;
        end
        check("ascending order", sorted, 1);
        check("same values (sum preserved)", after_sum, orig_sum);

        repeat (3) @(posedge clk);
        #1;
        check("PC still parked on HALT", pc, 32'h68);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
