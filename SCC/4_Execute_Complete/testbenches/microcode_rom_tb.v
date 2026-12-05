`timescale 1ns/1ns
// microcode_rom unit test: loads the REAL microcode image (testbenches/
// mul_microcode.mem, built by `make ucode` from microcode/mul_microcode.asm with the
// class assembler) and checks its structure.
//   - big-endian byte layout: word 0 reads back exactly as the .lst shows
//   - the 4 vector slots (0x00, 0x04, 0x08, 0x0C) are unconditional B's
//   - MUL vectors (0x00, 0x04) land on "MOV R11, #0" (no flags)
//     MULS vectors (0x08, 0x0C) land on "MOV R11, #1" (compute flags)
//   - the routine contains exactly one HALT (the micro-return) and a SAVF
//     (MULS publishing its flags)
module microcode_rom_tb;
    reg  [31:0] uaddr = 32'h0;
    wire [31:0] uinst;

    microcode_rom dut (.uaddr(uaddr), .uinst(uinst));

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

    // read the ROM word at byte address a
    reg [31:0] w;
    task rd;
        input [31:0] a;
        begin uaddr = a; #1; w = uinst; end
    endtask

    // branch target of the B at address a: a + sext(imm16)
    reg [31:0] tgt;
    task target_of;
        input [31:0] a;
        begin rd(a); tgt = a + {{16{w[15]}}, w[15:0]}; end
    endtask

    integer i, n_halt, n_savf, halt_at;

    initial begin
        $dumpfile("microcode_rom_dump.vcd");
        $dumpvars(0, microcode_rom_tb);
        #1;

        rd(32'h0);
        check("word 0 (B mul_entry, big-endian)", w, 32'hC0000010);

        for (i = 0; i < 4; i = i + 1) begin
            rd(4*i);
            check("vector slot is unconditional B", w[31:25], 7'b1100000);
        end
        target_of(32'h00); rd(tgt); check("MUL reg  vector -> MOV R11, #0", w, 32'h01600000);
        target_of(32'h04); rd(tgt); check("MUL imm  vector -> MOV R11, #0", w, 32'h01600000);
        target_of(32'h08); rd(tgt); check("MULS reg vector -> MOV R11, #1", w, 32'h01600001);
        target_of(32'h0C); rd(tgt); check("MULS imm vector -> MOV R11, #1", w, 32'h01600001);

        n_halt = 0; n_savf = 0; halt_at = -1;
        for (i = 0; i < 256; i = i + 1) begin
            rd(4*i);
            if (w === 32'hD0000000) begin n_halt = n_halt + 1; halt_at = 4*i; end
            if (w[31:25] === 7'b0001110) n_savf = n_savf + 1;
        end
        check("exactly one HALT (micro-return)", n_halt, 1);
        check("SAVF present (MULS flags)", n_savf, 1);
        $display("micro-return HALT at 0x%0h", halt_at);

        $display("%0d passed, %0d failed", passes, fails);
        $finish;
    end
endmodule
