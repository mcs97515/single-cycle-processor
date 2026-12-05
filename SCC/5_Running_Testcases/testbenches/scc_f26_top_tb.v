`timescale 1ns/1ns
module scc_f26_top_tb;

    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire halt_f;
    wire [1:0] err_f;
    wire [31:0] inst_mem_v;
    wire [31:0] data_mem_in_v;

    scc_f26_top #(.MEM_FILE("cp3_loop.mem")) dut (   // any real program; this is a CP1 smoke test with no checks
        .clk           (clk),
        .clk_en        (clk_en),
        .rst           (rst),
        .halt_f        (halt_f),
        .err_f         (err_f),
        .inst_mem_v    (inst_mem_v),
        .data_mem_in_v (data_mem_in_v)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("scc_f26_top_dump.vcd");
        $dumpvars(0, scc_f26_top_tb);
        repeat (3) @(posedge clk);
        #1;   // release reset just AFTER the edge, never on it
        rst = 1'b0;
        repeat (10) @(posedge clk);
        $finish;
    end

endmodule
