`timescale 1ns/1ns
// branch_predict unit test: look-ahead (B at PC+4, zero-cycle), current-slot
// fallback, current-slot priority when both are B, and that nothing other
// than an unconditional B (B.cond, BR, ALU, HALT) is ever predicted.
module branch_predict_tb;
    reg  [31:0] pc = 32'h0;
    reg  [31:0] instruction = 32'h0;
    reg  [31:0] next_instruction = 32'h0;
    wire [31:0] prefetch_addr;
    wire        predict_taken;
    wire [31:0] predict_target;

    branch_predict dut (
        .pc               (pc),
        .instruction      (instruction),
        .next_instruction (next_instruction),
        .prefetch_addr    (prefetch_addr),
        .predict_taken    (predict_taken),
        .predict_target   (predict_target)
    );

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

    // drive one case: pc, current word, word at pc+4
    task drive;
        input [31:0] p;
        input [31:0] cur;
        input [31:0] nxt;
        begin
            pc = p; instruction = cur; next_instruction = nxt; #1;
        end
    endtask

    initial begin
        $dumpfile("branch_predict_dump.vcd");
        $dumpvars(0, branch_predict_tb);

        $display("-- no branch anywhere --");
        drive(32'h10, 32'h22000001, 32'h75C02000);      // ADD, CMP
        check("prefetch_addr = pc+4", prefetch_addr, 32'h14);
        check("predict_taken", predict_taken, 1'b0);

        $display("-- look-ahead: B at PC+4, backward (cp3_loop 0x28/0x2C) --");
        drive(32'h28, 32'hC2000008, 32'hC000FFD8);      // B.eq current, B -0x28 next
        check("prefetch_addr", prefetch_addr, 32'h2C);
        check("predict_taken", predict_taken, 1'b1);
        check("target = (pc+4)+imm = 0x04", predict_target, 32'h04);

        $display("-- look-ahead: B at PC+4, forward (cp2_demo 0x0C/0x10) --");
        drive(32'h0C, 32'h23060064, 32'hC0000008);
        check("predict_taken", predict_taken, 1'b1);
        check("target = 0x10+8 = 0x18", predict_target, 32'h18);

        $display("-- fallback: current word is B --");
        drive(32'h08, 32'hC00003F8, 32'h00000000);
        check("predict_taken", predict_taken, 1'b1);
        check("target = pc+imm = 0x400", predict_target, 32'h400);

        $display("-- fallback: negative imm sign-extended --");
        drive(32'h408, 32'hC000FBFC, 32'h00000000);
        check("target = 0x408-1028 = 0x4", predict_target, 32'h4);

        $display("-- both current and next are B: current wins --");
        drive(32'h100, 32'hC0000010, 32'hC0000040);
        check("predict_taken", predict_taken, 1'b1);
        check("target = current B's (0x110)", predict_target, 32'h110);

        $display("-- only unconditional B is predicted --");
        drive(32'h20, 32'h00000000, 32'hC2200008);      // B.ne at PC+4
        check("B.cond at PC+4: not predicted", predict_taken, 1'b0);
        drive(32'h20, 32'hC220FFF8, 32'h00000000);      // B.ne current
        check("B.cond current: not predicted", predict_taken, 1'b0);
        drive(32'h20, 32'h00000000, 32'hC4600000);      // BR R3 at PC+4
        check("BR at PC+4: not predicted", predict_taken, 1'b0);
        drive(32'h20, 32'hD0000000, 32'hD0000000);      // HALT, HALT
        check("HALT: not predicted", predict_taken, 1'b0);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
