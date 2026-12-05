// Instruction select (ID stage).
//
// What: picks the instruction word that decode sees.
// Why: while a multiply runs, the datapath executes words from the
// microcode ROM instead of the program.
// How: a mux picks the ROM word when the microcode handler is running,
// otherwise the program's word from instruction memory.

module steer_inst (
    input  [31:0] prog_inst,   // program word at PC
    input  [31:0] ucode_inst,  // microcode ROM word
    input         running,     // a microcode routine is running
    output [31:0] instruction  // word decode sees
);

    mux2 u_mux (
        .in0 (prog_inst),
        .in1 (ucode_inst),
        .sel (running),
        .out (instruction)
    );

endmodule
