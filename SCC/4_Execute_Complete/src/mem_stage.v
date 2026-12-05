// Memory stage. Structural only: instances and wires.
//
// What: decides whether this cycle's writes happen.
// Why: a write must only happen once per instruction, and the multiply
// microcode must never write memory.
// How: commit_gate passes the register and memory write enables only when
// clk_en is high, and blocks memory writes while the microcode runs. The
// data memory address is the ALU result and the store data is read port 2,
// so those reach the memory ports in scc.v with no extra logic.

module mem_stage (
    input  clk_en,
    input  reg_write_en,             // decode's register write enable
    input  mem_write_en,             // decode's memory write enable
    input  running,                  // microcode handler is running
    output reg_write,                // to the register file
    output mem_write                 // to the data memory
);

    commit_gate u_commit_gate (
        .clk_en       (clk_en),
        .reg_write_en (reg_write_en),
        .mem_write_en (mem_write_en),
        .running      (running),
        .reg_write    (reg_write),
        .mem_write    (mem_write)
    );

endmodule
