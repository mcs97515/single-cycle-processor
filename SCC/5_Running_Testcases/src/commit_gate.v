// Write commit gate (MEM stage).
//
// What: passes the register and memory write enables only on cycles where
// the instruction really completes.
// Why: when clk_en is low the PC holds and the same instruction stays in
// the core for several cycles. Without this gate, an instruction like
// ADD R0, R0, #1 would write again on every one of them. The multiply
// microcode must also never write memory, and a divide by zero must write
// nothing.
// How: both writes need clk_en. Memory writes are also blocked while the
// microcode runs. Register writes from microcode go to the scratchpad bank
// (steer_rf_ports), so they are allowed. Register writes are blocked on a
// divide by zero. flags_register uses clk_en itself.

module commit_gate (
    input      clk_en,           // core clock enable
    input      reg_write_en,     // decode's register write enable
    input      mem_write_en,     // decode's memory write enable
    input      running,          // microcode is running
    input      div_zero,         // DIV or DIVS by zero
    output reg reg_write,        // register write, gated
    output reg mem_write         // memory write, gated
);

    always @(*) begin
        reg_write = clk_en & reg_write_en & ~div_zero;
        mem_write = clk_en & mem_write_en & ~running;
    end

endmodule
