`define SCC_MEM_FILE "SCC5_sqrt.mem"
// Group 1 CP4 additional program: Integer Square Root (SCC5_sqrt.asm).
//
// Group 1 provided a general testbench instead of one for this program, so we
// generated a working one for it here rather than interpreting their top-level
// testbench. The line above loads testbenches/SCC5_sqrt.mem (what `make asm`
// writes); delete it to load output.mem instead.
//
//   make ucode
//   make asm ASM=testbenches/SCC5_sqrt.asm
//   make run TB=SCC5_sqrt_tb        (or make sim TB=SCC5_sqrt_tb)
//
// What the program does: for each of the 10 inputs at 0x400 it finds the
// largest whole number whose square is <= the input (unsigned), and stores it
// at 0x440 + 4n. It builds the root one bit at a time from bit 15 down, using
// MUL (run as microcode) to square each trial value and CMP + B.LS to keep the
// bit, so every input runs 16 multiplies (160 in all).
//
// Checks (self-checking, PASS/FAIL per check):
//   - the program reaches HALT (at 0x50) within the timeout, with err_f = 2'b01
//   - every root at 0x440-0x464 in scc_out.txt equals the root this testbench
//     computes itself from the input (binary search in 64-bit arithmetic), and
//     equals the value in the program's comments
//   - the 10 inputs at 0x400-0x424 are unchanged
//   - (our SCC only) 160 MUL instructions were run as microcode
// Results are read from scc_out.txt, which the memory model writes on HALT.
`timescale 1ns/1ns

module SCC5_sqrt_tb;
    reg clk = 0;
    reg clk_en = 1;
    reg rst = 1;

    wire        halt_f;
    wire [1:0]  err_f;
    wire [31:0] inst_mem_v;
    wire [31:0] data_mem_in_v;

`ifdef SCC_MEM_FILE
    scc_f26_top #(.MEM_FILE(`SCC_MEM_FILE)) dut (
`else
    scc_f26_top dut (
`endif
        .clk           (clk),
        .clk_en        (clk_en),
        .rst           (rst),
        .halt_f        (halt_f),
        .err_f         (err_f),
        .inst_mem_v    (inst_mem_v),
        .data_mem_in_v (data_mem_in_v)
    );

    always #5 clk = ~clk;

    localparam N = 10;
    reg [31:0] in_exp   [0:N-1];   // inputs, as written in the program
    reg [31:0] root_doc [0:N-1];   // roots from the program's comments
    reg [31:0] in_got   [0:N-1];
    reg [31:0] root_got [0:N-1];
    reg        in_found [0:N-1];
    reg        root_found [0:N-1];

    integer passes = 0, fails = 0;
    integer k, fd, matched, cycles = 0, muls = 0;
    reg [31:0] addr, value;
    reg [8*80-1:0] line;

    task check;
        input [8*64-1:0] name;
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

    // floor(sqrt(n)) for an unsigned 32-bit n, by binary search on 64-bit squares
    function [31:0] isqrt;
        input [31:0] n;
        reg [63:0] lo, hi, mid;
        begin
            lo = 0; hi = 64'd65536;          // root is always < 65536
            while (hi - lo > 1) begin
                mid = (lo + hi) >> 1;
                if (mid * mid <= {32'b0, n}) lo = mid; else hi = mid;
            end
            isqrt = lo[31:0];
        end
    endfunction

    always @(posedge clk) if (!rst && !halt_f) begin
        cycles = cycles + 1;
        if (dut.u_scc.ucode_entry) muls = muls + 1;   // our SCC: one entry per MUL
    end

    initial begin
        $dumpfile("SCC5_sqrt_dump.vcd");
        $dumpvars(0, SCC5_sqrt_tb);

        in_exp[0] = 32'd0;          root_doc[0] = 32'd0;
        in_exp[1] = 32'd1;          root_doc[1] = 32'd1;
        in_exp[2] = 32'd2;          root_doc[2] = 32'd1;
        in_exp[3] = 32'd4;          root_doc[3] = 32'd2;
        in_exp[4] = 32'd15;         root_doc[4] = 32'd3;
        in_exp[5] = 32'd16;         root_doc[5] = 32'd4;
        in_exp[6] = 32'd99;         root_doc[6] = 32'd9;
        in_exp[7] = 32'd100;        root_doc[7] = 32'd10;
        in_exp[8] = 32'd1000000;    root_doc[8] = 32'd1000;
        in_exp[9] = 32'hFFFFFFFF;   root_doc[9] = 32'd65535;
        for (k = 0; k < N; k = k + 1) begin
            in_found[k] = 0; root_found[k] = 0;
        end

        repeat (3) @(posedge clk);
        #1;                       // release reset just after an edge, never on it
        rst = 1'b0;

        fork : run
            begin wait (halt_f === 1'b1); disable run; end
            begin
                repeat (100000) @(posedge clk);
                $display("FAIL: no HALT within 100000 cycles (PC=0x%h)", dut.u_scc.inst_mem_addr_v);
                fails = fails + 1;
                $display("%0d passed, %0d failed", passes, fails);
                $finish;
            end
        join
        #1;                       // the memory model writes scc_out.txt on the rising edge of halt_f
        $display("-- HALT after %0d cycles --", cycles);
        check("err_f = 01 (normal HALT)", err_f, 2'b01);
        check("PC parked on HALT (0x50)", dut.u_scc.inst_mem_addr_v, 32'h50);
        check("MULs run as microcode (16 per input)", muls, 16 * N);

        fd = $fopen("scc_out.txt", "r");
        if (fd == 0) begin
            $display("FAIL: cannot open scc_out.txt (the memory model writes it on HALT)");
            fails = fails + 1;
        end else begin
            matched = $fgets(line, fd);    // header line
            while ($fgets(line, fd)) begin
                matched = $sscanf(line, "0x%h,0x%h", addr, value);
                if (matched == 2) begin
                    if (addr >= 32'h400 && addr < 32'h400 + 4*N && addr[1:0] == 0) begin
                        in_got[(addr - 32'h400) >> 2] = value; in_found[(addr - 32'h400) >> 2] = 1;
                    end
                    if (addr >= 32'h440 && addr < 32'h440 + 4*N && addr[1:0] == 0) begin
                        root_got[(addr - 32'h440) >> 2] = value; root_found[(addr - 32'h440) >> 2] = 1;
                    end
                end
            end
            $fclose(fd);

            $display("-- roots at 0x440 + 4n --");
            for (k = 0; k < N; k = k + 1) begin
                if (!root_found[k]) begin
                    $display("FAIL: root %0d @ 0x%h not in scc_out.txt", k, 32'h440 + 4*k);
                    fails = fails + 1;
                end else begin
                    check("root vs computed isqrt(input)", root_got[k], isqrt(in_exp[k]));
                    check("root vs program comment", root_got[k], root_doc[k]);
                end
            end
            $display("-- inputs at 0x400 + 4n unchanged --");
            for (k = 0; k < N; k = k + 1) begin
                if (!in_found[k]) begin
                    $display("FAIL: input %0d @ 0x%h not in scc_out.txt", k, 32'h400 + 4*k);
                    fails = fails + 1;
                end else
                    check("input", in_got[k], in_exp[k]);
            end
        end

        $display("%0d passed, %0d failed", passes, fails);
        if (fails == 0) $display("INTEGER SQUARE ROOT TEST PASSED");
        else            $display("INTEGER SQUARE ROOT TEST FAILED");
        $finish;
    end
endmodule
