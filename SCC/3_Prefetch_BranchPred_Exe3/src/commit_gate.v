// Gates every architectural write with clk_en.
// When clk_en is low the PC holds, so the same instruction sits in the core
// for multiple cycles; without this gate an instruction like
// ADD R0, R0, #1 would re-execute (and re-write) on every one of them.
// (flags_register.v takes clk_en directly.)

module commit_gate (
    input  clk_en,
    input  reg_write_en,
    input  mem_write_en,
    output reg_write,
    output mem_write
);

    assign reg_write = clk_en & reg_write_en;
    assign mem_write = clk_en & mem_write_en;

endmodule
