// Fetch enables (IF stage).
//
// What: says when instructions are fetched and when the PC may move.
// Why: the core must stop on HALT, and the PC must hold while a multiply's
// microcode runs, so the multiply stays the current instruction.
// How: instruction fetch is on whenever the core is out of reset. The PC
// moves only when clk_en is high, there is no HALT and the microcode handler
// is not stalling. halt_f comes from the handler, which ignores the HALT at
// the end of a microcode routine.

module fetch_enable (
    input      rst,
    input      clk_en,
    input      halt_f,
    input      stall,
    output reg inst_mem_en,
    output reg pc_en
);

    always @(*) begin
        inst_mem_en = ~rst;
        pc_en       = clk_en & ~halt_f & ~stall;
    end

endmodule
