// Microcode handler (ID stage).
//
// What: runs MUL, MULS, DIV and DIVS as microcode. The routines are class
// ISA code in the microcode ROM (microcode/mul_microcode.asm), and this
// module steps through them.
// Why: the ALU has no multiplier or divider. The handout asks for multiplies
// done in microcode, without changing any program register except Rd and
// R12. Divides work the same way (ISA F2026.3).
// How: two states, idle (running = 0) and run (running = 1).
//   Entry: the program's instruction is MUL, MULS, DIV or DIVS. The PC is
//   held, the operands are copied into the scratchpad registers
//   (steer_rf_ports), Rd is saved, and the micro-PC jumps to the vector for
//   this form:
//   0x00 MUL reg, 0x04 MUL imm, 0x08 MULS reg, 0x0C MULS imm,
//   0x10 DIV reg, 0x14 DIV imm, 0x18 DIVS reg, 0x1C DIVS imm.
//   Run: ID decodes the ROM word at the micro-PC, and it executes on the
//   normal datapath using the scratchpad registers and scratchpad flags. The
//   micro-PC moves by 4 each cycle, or by the offset on a micro B or a taken
//   B.cond. The PC stays held.
//   Exit: the routine ends with HALT. While running, a HALT is the return
//   from the routine, not a real halt. The result is copied to Rd and R12,
//   the PC moves on, and the handler goes back to idle.
// Divide by zero: when a DIV or DIVS has a divisor of 0, div_zero is high.
// The routine does not start, the PC stays on the DIV, and the stages block
// its register and flag writes, so nothing is written. On that clock edge
// div_error is set, and it stays set until reset. It keeps div_zero high and
// drives err_f = 2'b10. err_f comes from this register and not from the
// divisor compare, because the compare can pulse for an instant while a new
// word's operands settle, and a testbench watching err_f would see it.
// A real HALT is detected from the program's own word, not from the decoded
// word. On the cycle the routine returns, running drops while the decoded
// word is still the routine's HALT, which would otherwise look like a halt.

module microcode_handler (
    input             clk,               // clock
    input             rst,               // back to idle, clears div_error
    input             clk_en,            // core clock enable
    input             is_mul,            // decoded word is MUL or MULS
    input             is_div,            // decoded word is DIV or DIVS
    input             set_flags,         // S bit (MULS, DIVS)
    input             is_alu_imm,        // immediate form
    input      [3:0]  dest_reg,          // Rd of the decoded word
    input      [31:0] divisor,           // ALU B operand: Rt or the immediate
    input             is_halt,           // decoded word is HALT
    input      [31:0] prog_inst,         // the program's own word from memory
    input             is_branch_uncond,  // decoded word is B
    input             cond_taken,        // B.cond taken
    input      [31:0] imm,               // sign-extended immediate
    output reg        running,           // 1 while a routine runs
    output reg        entry,             // a routine starts this cycle
    output reg        exit,              // routine returns this cycle
    output reg [31:0] upc,               // micro-PC, the ROM address
    output reg [3:0]  saved_rd,          // the instruction's Rd
    output reg        stall,             // hold the program's PC
    output reg        div_zero,          // DIV or DIVS by zero: stop, write nothing
    output reg        div_error,         // set by a divide by zero, held until reset
    output reg        flag_block,        // no flag writes: the instruction's own word, or div_zero
    output reg        halt_f             // real HALT from the program only
);

    reg [31:0] upc_next;    // micro-PC for the next step
    reg [31:0] vector;      // routine start address for this instruction form
    // next values of the state registers (worked out below, stored on the clock edge)
    reg        running_d;
    reg [31:0] upc_d;
    reg [3:0]  saved_rd_d;
    reg        div_error_d;

    // All decisions are combinational (blocking =). The clocked block below
    // only stores the next values (nonblocking <=).

    always @(*) begin
        div_zero = (is_div & ~running & (divisor == 32'h0)) | div_error;
        entry    = (is_mul | is_div) & ~running & ~div_zero;
        exit     = running & is_halt;
        stall    = entry | (running & ~exit) | div_zero;
        flag_block = entry | div_zero;
        halt_f   = (prog_inst[31:25] == 7'b1101000) & ~running;

        if (is_branch_uncond | cond_taken)
            upc_next = upc + imm;
        else
            upc_next = upc + 32'd4;

        vector = {27'h0, is_div, set_flags, is_alu_imm, 2'b00};

        // next state: hold, unless a routine starts, returns or steps
        running_d   = running;
        upc_d       = upc;
        saved_rd_d  = saved_rd;
        div_error_d = div_error | div_zero;
        if (entry) begin
            running_d  = 1'b1;
            upc_d      = vector;
            saved_rd_d = dest_reg;
        end else if (exit) begin
            running_d  = 1'b0;
            upc_d      = 32'h0;
        end else if (running) begin
            upc_d      = upc_next;
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            running   <= 1'b0;
            upc       <= 32'h0;
            saved_rd  <= 4'h0;
            div_error <= 1'b0;
        end else if (clk_en) begin
            running   <= running_d;
            upc       <= upc_d;
            saved_rd  <= saved_rd_d;
            div_error <= div_error_d;
        end
    end

endmodule
