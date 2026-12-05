// Microcode handler (ID stage).
//
// What: runs MUL and MULS as microcode. The multiply routines are class ISA
// code in the microcode ROM (microcode/mul_microcode.asm), and this module
// steps through them.
// Why: the ALU has no multiplier. The handout asks for multiplies done in
// microcode, without changing any program register except Rd and R12.
// How: two states, idle (running = 0) and run (running = 1).
//   Entry: the program's instruction is MUL or MULS. The PC is held, the
//   operands are copied into the scratchpad registers (steer_rf_ports), Rd is
//   saved, and the micro-PC jumps to the vector for this form:
//   0x00 MUL reg, 0x04 MUL imm, 0x08 MULS reg, 0x0C MULS imm.
//   Run: ID decodes the ROM word at the micro-PC, and it executes on the
//   normal datapath using the scratchpad registers and scratchpad flags. The
//   micro-PC moves by 4 each cycle, or by the offset on a micro B or a taken
//   B.cond. The PC stays held.
//   Exit: the routine ends with HALT. While running, a HALT is the return
//   from the routine, not a real halt. The product is copied to Rd and R12,
//   the PC moves on, and the handler goes back to idle.
// A real HALT is detected from the program's own word, not from the decoded
// word. On the cycle the routine returns, running drops while the decoded
// word is still the routine's HALT, which would otherwise look like a halt.

module microcode_handler (
    input             clk,
    input             rst,
    input             clk_en,
    input             is_mul,            // decoded word is MUL or MULS
    input             set_flags,         // S bit (MULS)
    input             is_alu_imm,        // immediate form
    input      [3:0]  dest_reg,          // Rd of the decoded word
    input             is_halt,           // decoded word is HALT
    input      [31:0] prog_inst,         // the program's own word from memory
    input             is_branch_uncond,  // decoded word is B
    input             cond_taken,        // B.cond taken
    input      [31:0] imm,               // sign-extended immediate
    output reg        running,           // 1 while a routine runs
    output reg        entry,             // multiply starts this cycle
    output reg        exit,              // routine returns this cycle
    output reg [31:0] upc,               // micro-PC, the ROM address
    output reg [3:0]  saved_rd,          // the multiply's Rd
    output reg        stall,             // hold the program's PC
    output reg        halt_f             // real HALT from the program only
);

    reg [31:0] upc_next;    // micro-PC for the next step
    reg [31:0] vector;      // routine start address for this multiply form

    always @(*) begin
        entry  = is_mul & ~running;
        exit   = running & is_halt;
        stall  = entry | (running & ~exit);
        halt_f = (prog_inst[31:25] == 7'b1101000) & ~running;

        if (is_branch_uncond | cond_taken)
            upc_next = upc + imm;
        else
            upc_next = upc + 32'd4;

        vector = {28'h0, set_flags, is_alu_imm, 2'b00};
    end

    always @(posedge clk) begin
        if (rst) begin
            running  <= 1'b0;
            upc      <= 32'h0;
            saved_rd <= 4'h0;
        end else if (clk_en) begin
            if (entry) begin
                running  <= 1'b1;
                upc      <= vector;
                saved_rd <= dest_reg;
            end else if (exit) begin
                running  <= 1'b0;
                upc      <= 32'h0;
            end else if (running) begin
                upc      <= upc_next;
            end
        end
    end

endmodule
