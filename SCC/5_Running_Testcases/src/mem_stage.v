// Memory stage. Structural only: instances and wires.
//
// What: decides whether this cycle's writes happen, and picks the data
// memory address.
// Why: a write must only happen once per instruction, and the microcode must
// never write memory. PUSH and POP address memory through R13 instead of the
// ALU.
// How: commit_gate passes the register and memory write enables only when
// clk_en is high, and blocks memory writes while the microcode runs.
// stack_unit gives the address (the ALU result, or the stack address for
// PUSH and POP), the new R13 and the S flag change. The store data is read
// port 2, so it reaches the memory port in scc.v with no extra logic.

module mem_stage #(
    parameter [31:0] STACK_BASE = 32'h0000FFC0
) (
    input  clk_en,                   // core clock enable
    input  reg_write_en,             // decode's register write enable
    input  mem_write_en,             // decode's memory write enable
    input  running,                  // microcode handler is running
    input  div_zero,                 // DIV or DIVS by zero: no register write
    input         is_push,           // PUSH
    input         is_pop,            // POP
    input  [3:0]  dest_reg,          // Rd
    input  [31:0] sp,                // R13, from read port 1
    input  [31:0] alu_result,        // LOAD/STOR address
    output reg_write,                // to the register file
    output mem_write,                // to the data memory
    output [31:0] mem_addr,          // to the data memory
    output        sp_write,          // PUSH or POP moves R13
    output [31:0] sp_next,           // the new R13
    output        pop_empty,         // POP on an empty stack: Rd = 0
    output        s_set,             // PUSH filled the stack: set S
    output        s_clr              // POP removed an entry: clear S
);

    commit_gate u_commit_gate (
        .clk_en       (clk_en),
        .reg_write_en (reg_write_en),
        .mem_write_en (mem_write_en),
        .running      (running),
        .div_zero     (div_zero),
        .reg_write    (reg_write),
        .mem_write    (mem_write)
    );

    stack_unit #(.STACK_BASE(STACK_BASE)) u_stack_unit (
        .is_push    (is_push),
        .is_pop     (is_pop),
        .dest_reg   (dest_reg),
        .sp         (sp),
        .alu_result (alu_result),
        .mem_addr   (mem_addr),
        .sp_write   (sp_write),
        .sp_next    (sp_next),
        .pop_empty  (pop_empty),
        .s_set      (s_set),
        .s_clr      (s_clr)
    );

endmodule
