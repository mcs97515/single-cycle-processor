// Write commit gate (MEM stage).
//
// What: passes the register and memory write enables only on cycles where
// the instruction really completes.
// Why: when clk_en is low the PC holds and the same instruction stays in
// the core for several cycles. Without this gate, an instruction like
// ADD R0, R0, #1 would write again on every one of them. The multiply
// microcode must also never write memory.
// How: both writes need clk_en. Memory writes are also blocked while the
// microcode runs. Register writes from microcode go to the scratchpad bank
// (steer_rf_ports), so they are allowed. flags_register uses clk_en itself.

module commit_gate (
    input      clk_en,
    input      reg_write_en,     // decode's register write enable
    input      mem_write_en,     // decode's memory write enable
    input      running,          // microcode is running
    output reg reg_write,
    output reg mem_write
);

    always @(*) begin
        reg_write = clk_en & reg_write_en;
        mem_write = clk_en & mem_write_en & ~running;
    end

endmodule
