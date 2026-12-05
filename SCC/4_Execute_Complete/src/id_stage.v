// Instruction Decode stage. Structural only: instances and wires.
//
// What: turns the current instruction word into register numbers, the
// immediate and the control signals for the rest of the datapath.
// Why: MUL and MULS run as microcode, so ID also decides which word is
// decoded, the program's word or a word from the microcode ROM.
// How: microcode_handler watches for MUL/MULS, holds the PC and steps a
// micro-PC through the ROM. steer_inst sends the program word or the ROM word
// to decode. steer_rf_read2 picks the register for read port 2 (Rd for
// STOR, MOVT and SAVF, otherwise op2).

module id_stage (
    input         clk,
    input         rst,
    input         clk_en,
    input  [31:0] prog_inst,         // program word at PC
    input  [31:0] ucode_inst,        // microcode ROM word at the micro-PC
    input         cond_taken,        // B.cond taken, from EXE (micro-branches)
    // fields and controls used by the other stages
    output [31:0] imm,
    output [3:0]  dest_reg,
    output [3:0]  op1_reg,
    output [3:0]  read2_reg,
    output [3:0]  condition,
    output        is_branch_cond,
    output        is_load,
    output        is_mov,
    output        is_movt,
    output        is_mov_reg,
    output        is_movf,
    output        is_clr,
    output        is_set,
    output        is_lsl,
    output        is_lsr,
    output        is_savf,
    output        reg_write_en,
    output        mem_read_en,
    output        mem_write_en,
    output        alu_src_imm,
    output        set_flags,
    output [2:0]  alu_op,
    // microcode handler
    output        running,
    output        entry,
    output        exit,
    output [31:0] upc,
    output [3:0]  saved_rd,
    output        stall,
    output        halt_f
);

    wire [31:0] id_instruction;
    wire [3:0]  op2_reg;
    wire        is_branch, is_branch_uncond, is_halt, is_store;
    wire        is_alu_reg, is_alu_imm, is_mul;
    wire        is_push, is_pop, is_br;           // decoded only, not executed yet
    wire        reads_dest;

    steer_inst u_steer_inst (
        .prog_inst   (prog_inst),
        .ucode_inst  (ucode_inst),
        .running     (running),
        .instruction (id_instruction)
    );

    decode u_decode (
        .instruction      (id_instruction),
        .imm              (imm),
        .dest_reg         (dest_reg),
        .op1_reg          (op1_reg),
        .op2_reg          (op2_reg),
        .condition        (condition),
        .is_branch        (is_branch),
        .is_branch_uncond (is_branch_uncond),
        .is_branch_cond   (is_branch_cond),
        .is_halt          (is_halt),
        .is_load          (is_load),
        .is_store         (is_store),
        .is_alu_reg       (is_alu_reg),
        .is_alu_imm       (is_alu_imm),
        .is_mov           (is_mov),
        .is_mul           (is_mul),
        .is_mov_reg       (is_mov_reg),
        .is_movf          (is_movf),
        .is_movt          (is_movt),
        .is_clr           (is_clr),
        .is_set           (is_set),
        .is_lsl           (is_lsl),
        .is_lsr           (is_lsr),
        .is_savf          (is_savf),
        .is_push          (is_push),
        .is_pop           (is_pop),
        .is_br            (is_br),
        .reads_dest       (reads_dest),
        .reg_write_en     (reg_write_en),
        .mem_read_en      (mem_read_en),
        .mem_write_en     (mem_write_en),
        .alu_src_imm      (alu_src_imm),
        .set_flags        (set_flags),
        .alu_op           (alu_op)
    );

    microcode_handler u_microcode_handler (
        .clk              (clk),
        .rst              (rst),
        .clk_en           (clk_en),
        .is_mul           (is_mul),
        .set_flags        (set_flags),
        .is_alu_imm       (is_alu_imm),
        .dest_reg         (dest_reg),
        .is_halt          (is_halt),
        .prog_inst        (prog_inst),
        .is_branch_uncond (is_branch_uncond),
        .cond_taken       (cond_taken),
        .imm              (imm),
        .running          (running),
        .entry            (entry),
        .exit             (exit),
        .upc              (upc),
        .saved_rd         (saved_rd),
        .stall            (stall),
        .halt_f           (halt_f)               // real HALT only, never the micro-return
    );

    steer_rf_read2 u_steer_rf_read2 (
        .op2_reg   (op2_reg),
        .dest_reg  (dest_reg),
        .use_dest  (reads_dest),
        .read2_reg (read2_reg)
    );

endmodule
