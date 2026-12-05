// Instruction Decode stage. Structural only: instances and wires.
//
// What: turns the current instruction word into register numbers, the
// immediate and the control signals for the rest of the datapath.
// Why: MUL, MULS, DIV and DIVS run as microcode, so ID also decides which
// word is decoded, the program's word or a word from the microcode ROM.
// How: microcode_handler watches for MUL/MULS/DIV/DIVS, holds the PC and steps a
// micro-PC through the ROM. steer_inst sends the program word or the ROM word
// to decode. steer_rf_read2 picks the register for read port 2 (Rd for
// STOR, MOVT, SAVF and BR, otherwise op2).

module id_stage (
    input         clk,               // clock
    input         rst,               // reset
    input         clk_en,            // core clock enable
    input  [31:0] prog_inst,         // program word at PC
    input  [31:0] ucode_inst,        // microcode ROM word at the micro-PC
    input         cond_taken,        // B.cond taken, from EXE (micro-branches)
    input  [31:0] divisor,           // ALU B operand, checked for divide by zero
    // fields and controls used by the other stages
    output [31:0] imm,               // sign-extended immediate
    output [3:0]  dest_reg,          // Rd
    output [3:0]  op1_reg,           // read port 1 register (Rs, or R13 for PUSH/POP)
    output [3:0]  read2_reg,         // read port 2 register (Rt, or Rd)
    output [3:0]  condition,         // B.cond condition
    output        is_branch_cond,    // B.cond
    output        is_br,             // BR
    output        is_load,           // LOAD
    output        is_mov,            // MOV #imm
    output        is_movt,           // MOVT
    output        is_mov_reg,        // MOV register
    output        is_movf,           // MOVF
    output        is_clr,            // CLR
    output        is_set,            // SET
    output        is_lsl,            // LSL
    output        is_lsr,            // LSR
    output        is_savf,           // SAVF
    output        is_push,           // PUSH
    output        is_pop,            // POP
    output        reg_write_en,      // instruction writes a register
    output        mem_read_en,       // instruction reads memory
    output        mem_write_en,      // instruction writes memory
    output        alu_src_imm,       // ALU B is the immediate
    output        set_flags,         // update NZCV
    output [2:0]  alu_op,            // ALU operation
    // microcode handler
    output        running,           // a microcode routine is running
    output        entry,             // a routine starts this cycle
    output        exit,              // the routine returns this cycle
    output [31:0] upc,               // micro-PC, the ROM address
    output [3:0]  saved_rd,          // the MUL/DIV instruction's Rd
    output        stall,             // hold the PC
    output        div_zero,          // DIV or DIVS by zero: write nothing
    output        div_error,         // held after a divide by zero (err_f = 10)
    output        flag_block,        // no flag writes this cycle
    output        halt_f             // real HALT from the program
);

    wire [31:0] id_instruction;
    wire [3:0]  op2_reg;
    wire        is_branch, is_branch_uncond, is_halt, is_store;
    wire        is_alu_reg, is_alu_imm, is_mul, is_div;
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
        .is_div           (is_div),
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
        .is_div           (is_div),
        .set_flags        (set_flags),
        .is_alu_imm       (is_alu_imm),
        .dest_reg         (dest_reg),
        .divisor          (divisor),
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
        .div_zero         (div_zero),
        .div_error        (div_error),
        .flag_block       (flag_block),
        .halt_f           (halt_f)               // real HALT only, never the micro-return
    );

    steer_rf_read2 u_steer_rf_read2 (
        .op2_reg   (op2_reg),
        .dest_reg  (dest_reg),
        .use_dest  (reads_dest),
        .read2_reg (read2_reg)
    );

endmodule
