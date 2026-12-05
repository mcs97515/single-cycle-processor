`timescale 1ns/1ns
// register_file unit test (CP4: two banks, 5-bit {bank, reg} addresses,
// two read ports, two write ports).
//   - basic write / read-back on both ports
//   - the program bank (0-15) and the microcode scratchpad bank (16-31) are
//     independent: writing scratchpad R2 doesn't change program R2
//   - R14 (XZR) reads 0 and ignores writes in BOTH banks
//   - port 2 wins when both ports write the same register on one edge
//   - writes only happen on enabled ports; reset clears every register
//     except program R13, the stack pointer, which resets to 0xFFC0
module register_file_tb;
    reg clk = 0, rst = 1;
    reg  [4:0]  rd1_addr = 0, rd2_addr = 0, wr1_addr = 0, wr2_addr = 0;
    reg         wr1_en = 0, wr2_en = 0;
    reg  [31:0] wr1_data = 0, wr2_data = 0;
    wire [31:0] rd1_data, rd2_data;

    register_file dut (
        .clk(clk), .rst(rst),
        .rd1_addr(rd1_addr), .rd2_addr(rd2_addr),
        .wr1_en(wr1_en), .wr1_addr(wr1_addr), .wr1_data(wr1_data),
        .wr2_en(wr2_en), .wr2_addr(wr2_addr), .wr2_data(wr2_data),
        .rd1_data(rd1_data), .rd2_data(rd2_data)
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

    task write1;   // one write on port 1, one clock
        input [4:0] a; input [31:0] d;
        begin
            wr1_en = 1; wr1_addr = a; wr1_data = d;
            @(posedge clk); #1;
            wr1_en = 0;
        end
    endtask

    task read1;
        input [4:0] a;
        begin rd1_addr = a; #1; end
    endtask

    integer i, nonzero;

    initial begin
        $dumpfile("register_file_dump.vcd");
        $dumpvars(0, register_file_tb);

        @(posedge clk); #1 rst = 0;

        $display("-- reset clears all 32 except program R13 --");
        nonzero = 0;
        for (i = 0; i < 32; i = i + 1)
            if (i != 13) begin read1(i); if (rd1_data !== 32'h0) nonzero = nonzero + 1; end
        check("registers nonzero after reset", nonzero, 0);
        read1(5'd13);  check("program R13 = stack base", rd1_data, 32'h0000FFC0);
        read1(5'd29);  check("scratchpad R13 cleared", rd1_data, 32'h0);

        $display("-- write / read on both ports --");
        write1(5'd2, 32'h11112222);
        read1(5'd2);           check("program R2 via read 1", rd1_data, 32'h11112222);
        rd2_addr = 5'd2; #1;   check("program R2 via read 2", rd2_data, 32'h11112222);

        $display("-- banks are independent --");
        write1(5'd18, 32'h5EAD0002);                   // scratchpad R2
        read1(5'd18);  check("scratchpad R2", rd1_data, 32'h5EAD0002);
        read1(5'd2);   check("program R2 unchanged", rd1_data, 32'h11112222);

        $display("-- R14 = XZR in both banks --");
        write1(5'd14, 32'hDEADBEEF);
        read1(5'd14);  check("program R14 reads 0", rd1_data, 32'h0);
        write1(5'd30, 32'hDEADBEEF);
        read1(5'd30);  check("scratchpad R14 reads 0", rd1_data, 32'h0);
        check("XZR write leaked into stored value", dut.regs[14] | dut.regs[30], 32'h0);

        $display("-- port 2 write --");
        wr2_en = 1; wr2_addr = 5'd12; wr2_data = 32'h0000ABCD;
        @(posedge clk); #1 wr2_en = 0;
        read1(5'd12);  check("program R12 via port 2", rd1_data, 32'h0000ABCD);

        $display("-- both ports, same register: port 2 wins --");
        wr1_en = 1; wr1_addr = 5'd12; wr1_data = 32'h1111FFFF;
        wr2_en = 1; wr2_addr = 5'd12; wr2_data = 32'h2222EEEE;
        @(posedge clk); #1 wr1_en = 0; wr2_en = 0;
        read1(5'd12);  check("R12 = port 2 data", rd1_data, 32'h2222EEEE);

        $display("-- both ports, different registers, same edge --");
        wr1_en = 1; wr1_addr = 5'd16; wr1_data = 32'hAAAA0000;
        wr2_en = 1; wr2_addr = 5'd17; wr2_data = 32'hBBBB0000;
        @(posedge clk); #1 wr1_en = 0; wr2_en = 0;
        read1(5'd16);  check("scratchpad R0 (port 1)", rd1_data, 32'hAAAA0000);
        read1(5'd17);  check("scratchpad R1 (port 2)", rd1_data, 32'hBBBB0000);

        $display("-- disabled ports don't write --");
        wr1_addr = 5'd2; wr1_data = 32'hBADBAD00; wr2_addr = 5'd3; wr2_data = 32'hBADBAD00;
        @(posedge clk); #1;
        read1(5'd2);   check("R2 kept (wr1_en=0)", rd1_data, 32'h11112222);
        read1(5'd3);   check("R3 kept (wr2_en=0)", rd1_data, 32'h0);

        $display("-- reset again --");
        rst = 1; @(posedge clk); #1 rst = 0;
        read1(5'd18);  check("scratchpad R2 cleared", rd1_data, 32'h0);
        read1(5'd12);  check("program R12 cleared", rd1_data, 32'h0);
        read1(5'd13);  check("program R13 back to stack base", rd1_data, 32'h0000FFC0);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
