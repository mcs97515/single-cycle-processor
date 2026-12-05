`timescale 1ns/1ns
//
// Program runner for any group's assembly program.
//
// What: loads a .mem file into scc_f26_top, releases reset and runs until
// HALT. The memory model then writes scc_out.txt, which the SelfChecker
// compares with the class emulator's output.
// Why: other groups' testbenches may read signals inside their own SCC, so
// they do not always compile on ours. This testbench uses only the
// top-level ports, so it runs any program on any group's SCC.
// How: make prog ASM=path/to/program.asm does every step. It sets MEM_FILE
// with iverilog -P. Reset is held for 3 clocks, and the run stops at HALT or
// after MAX_CYCLES.

module run_program_tb;
    parameter MEM_FILE   = "output.mem";
    parameter MAX_CYCLES = 2000000;

    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire        halt_f;
    wire [1:0]  err_f;
    wire [31:0] inst_mem_v;
    wire [31:0] data_mem_in_v;

    scc_f26_top #(.MEM_FILE(MEM_FILE)) dut (
        .clk           (clk),
        .clk_en        (clk_en),
        .rst           (rst),
        .halt_f        (halt_f),
        .err_f         (err_f),
        .inst_mem_v    (inst_mem_v),
        .data_mem_in_v (data_mem_in_v)
    );

    always #5 clk = ~clk;

    integer cycles = 0;
    always @(posedge clk) if (!rst && !halt_f) cycles = cycles + 1;

    initial begin
        $dumpfile("run_program_dump.vcd");
        $dumpvars(0, run_program_tb);

        repeat (3) @(posedge clk);
        #1;   // release reset just after the edge
        rst = 1'b0;

        fork : run
            begin wait (halt_f === 1'b1); disable run; end
            begin
                repeat (MAX_CYCLES) @(posedge clk);
                $display("FAIL: no HALT within %0d cycles", MAX_CYCLES);
                disable run;
            end
        join
        #5;
        if (halt_f === 1'b1)
            $display("HALT after %0d cycles, memory written to scc_out.txt", cycles);
        $finish;
    end
endmodule
