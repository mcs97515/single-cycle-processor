`define SCC_MEM_FILE "SCC5_temp.mem"
// Group 1 CP5 testcase: Celsius to Fahrenheit Converter (SCC5_temp.asm).
//
// Group 1 provided a general testbench instead of one for this program, so we
// generated a working one for it here rather than interpreting their top-level
// testbench. The line above loads testbenches/SCC5_temp.mem (what `make asm`
// writes); delete it to load output.mem instead.
//
//   make ucode
//   make asm ASM=testbenches/SCC5_temp.asm
//   make run TB=SCC5_temp_tb        (or make sim TB=SCC5_temp_tb)
//
// What the program does: converts a 25 C sensor reading to Fahrenheit x 100
// (7700 = 77.00 F): AND masks the reading, MULS x 18000, DIV / 5, DIVS / 2,
// DIVS / #10 (all four run as microcode), ADD #3200, then OR sets the marker
// bit and XORS #0 sets the flags. It writes no memory, so the result is read
// from register R1 (this testbench reads our SCC's register file, so it is
// specific to our SCC).
//
// Note on OR R1, R1, #0x8000: the immediate is sign-extended (0xFFFF8000), in
// our SCC and in the class emulator, so the OR sets bits 31-15, not only bit 15.
// The expected values below follow the ISA, so R1 ends as 0xFFFF9E14 and N = 1.
// The temperature is still R1[14:0] = 7700.
//
// Checks (self-checking, PASS/FAIL per check):
//   - HALT at 0x38 within the timeout, with err_f = 2'b01
//   - every value written to R1, in order, equals the value this testbench
//     computes from the input (25 C) step by step
//   - final R1, R1[14:0] = 7700 (77.00 F), R12 = 0 (remainder of the last DIVS)
//   - flags after XORS: N = 1, Z = 0, C = 0, V = 0
//   - 4 instructions ran as microcode (MULS, DIV, DIVS, DIVS)
`timescale 1ns/1ns

module SCC5_temp_tb;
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

    // signals for GTKWave
    wire [31:0] pc  = dut.u_scc.inst_mem_addr_v;
    wire [31:0] r1  = dut.u_scc.u_regs.u_register_file.regs[1];
    wire [31:0] r12 = dut.u_scc.u_regs.u_register_file.regs[12];
    wire        u_running = dut.u_scc.ucode_running;

    localparam NW = 9;                 // writes to R1, in program order
    reg [31:0] exp_w [0:NW-1];
    reg [31:0] got_w [0:15];
    reg [8*64-1:0] step [0:NW-1];
    integer nwr = 0, cycles = 0, ucode = 0, k;
    integer passes = 0, fails = 0;
    reg signed [31:0] c, f;

    task check;
        input [8*64-1:0] name;
        input [31:0] actual;
        input [31:0] expected;
        begin
            if (actual !== expected) begin
                $display("FAIL: %0s expected %0d (0x%h) got %0d (0x%h)", name, $signed(expected), expected, $signed(actual), actual);
                fails = fails + 1;
            end else begin
                $display("PASS: %0s = %0d (0x%h)", name, $signed(actual), actual);
                passes = passes + 1;
            end
        end
    endtask

    always @(posedge clk) if (!rst && !halt_f) begin
        cycles = cycles + 1;
        if (dut.u_scc.ucode_entry) ucode = ucode + 1;
        if (dut.u_scc.u_regs.wr1_en && dut.u_scc.u_regs.wr1_addr == 5'd1) begin
            if (nwr < 16) got_w[nwr] = dut.u_scc.u_regs.wr1_data;
            nwr = nwr + 1;
        end
    end

    initial begin
        $dumpfile("SCC5_temp_dump.vcd");
        $dumpvars(0, SCC5_temp_tb);

        // expected R1 after each instruction that writes it, from the 25 C input
        c = 25;
        exp_w[0] = c;                       step[0] = "MOV R1, #25";
        c = c & 32'h00FF;                   exp_w[1] = c;  step[1] = "AND R1, R1, R2 (mask)";
        c = c * 18000;                      exp_w[2] = c;  step[2] = "MULS R1, R1, R3 (x 18000)";
        c = c / 5;                          exp_w[3] = c;  step[3] = "DIV R1, R1, R4 (/ 5)";
        c = c / 2;                          exp_w[4] = c;  step[4] = "DIVS R1, R1, R5 (/ 2)";
        c = c / 10;                         exp_w[5] = c;  step[5] = "DIVS R1, R1, #10";
        f = c + 3200;                       exp_w[6] = f;  step[6] = "ADD R1, R1, #3200";
        f = f | 32'hFFFF8000;               exp_w[7] = f;  step[7] = "OR R1, R1, #0x8000 (sign-extended)";
        exp_w[8] = f ^ 32'h0;               step[8] = "XORS R1, R1, #0";

        repeat (3) @(posedge clk);
        #1;                       // release reset just after an edge, never on it
        rst = 1'b0;

        fork : run
            begin wait (halt_f === 1'b1); disable run; end
            begin
                repeat (20000) @(posedge clk);
                $display("FAIL: no HALT within 20000 cycles (PC=0x%h)", pc);
                fails = fails + 1;
                $display("%0d passed, %0d failed", passes, fails);
                $finish;
            end
        join
        #1;

        $display("-- HALT after %0d cycles --", cycles);
        check("err_f = 01 (normal HALT)", err_f, 2'b01);
        check("PC parked on HALT (0x38)", pc, 32'h38);
        check("instructions run as microcode (MULS, DIV, DIVS, DIVS)", ucode, 4);

        $display("-- every write to R1, in order --");
        check("number of writes to R1", nwr, NW);
        for (k = 0; k < NW && k < nwr; k = k + 1)
            check(step[k], got_w[k], exp_w[k]);

        $display("-- final state --");
        check("R1", r1, exp_w[NW-1]);
        check("R1[14:0] = Fahrenheit x 100 (7700 = 77.00 F)", {17'b0, r1[14:0]}, 32'd7700);
        check("R12 = remainder of the last DIVS", r12, 32'd0);
        check("N after XORS", dut.u_scc.flag_n, 1'b1);
        check("Z after XORS", dut.u_scc.flag_z, 1'b0);
        check("C after XORS", dut.u_scc.flag_c, 1'b0);
        check("V after XORS", dut.u_scc.flag_v, 1'b0);

        $display("%0d passed, %0d failed", passes, fails);
        if (fails == 0) $display("CELSIUS TO FAHRENHEIT TEST PASSED");
        else            $display("CELSIUS TO FAHRENHEIT TEST FAILED");
        $finish;
    end
endmodule
