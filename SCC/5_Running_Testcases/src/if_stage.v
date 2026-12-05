// Instruction Fetch stage. Structural only: instances and wires.
//
// What: holds the PC and picks the next PC every cycle.
// Why: one place for everything that decides which instruction is fetched.
// How: fetch_enable says when the PC may move (not in reset, not halted, not
// stalled by the microcode handler). branch_predict looks at the word at PC+4
// from the second instruction port, and an unconditional B there is taken in
// the same cycle. steer_branch picks between that prediction, a taken
// B.cond from EXE and a BR, and steer_pc chooses the branch target or PC+4.

module if_stage (
    input         clk,               // clock
    input         rst,               // PC = 0
    input         clk_en,            // core clock enable
    input         halt_f,            // real HALT from ID
    input         stall,             // microcode handler holds the PC
    input  [31:0] inst_mem_v,        // word at PC
    input  [31:0] inst_mem2_v,       // word at PC+4 (prefetch port)
    input  [31:0] imm,               // decode's sign-extended immediate (B.cond, BR offset)
    input         cond_taken,        // B.cond taken, from EXE
    input         is_br,             // current instruction BR
    input  [31:0] br_base,           // BR's Rd value, from read port 2
    output        inst_mem_en,       // instruction ports enable
    output [31:0] pc,                // instruction memory address
    output [31:0] prefetch_addr      // PC+4, second instruction port address
);

    wire        pc_en;
    wire [31:0] next_pc;
    wire [31:0] branch_target;
    wire        branching;
    wire        predict_taken;
    wire [31:0] predict_target;

    fetch_enable u_fetch_enable (
        .rst         (rst),
        .clk_en      (clk_en),
        .halt_f      (halt_f),
        .stall       (stall),
        .inst_mem_en (inst_mem_en),
        .pc_en       (pc_en)
    );

    branch_predict u_branch_predict (
        .pc               (pc),
        .instruction      (inst_mem_v),
        .next_instruction (inst_mem2_v),
        .prefetch_addr    (prefetch_addr),
        .predict_taken    (predict_taken),
        .predict_target   (predict_target)
    );

    steer_branch u_steer_branch (
        .pc             (pc),
        .imm            (imm),
        .cond_taken     (cond_taken),
        .is_br          (is_br),
        .br_base        (br_base),
        .predict_taken  (predict_taken),
        .predict_target (predict_target),
        .branch_target  (branch_target),
        .branching      (branching)
    );

    steer_pc u_steer_pc (
        .pc            (pc),
        .branch_target (branch_target),
        .branching     (branching),
        .pc_in         (next_pc)
    );

    program_counter u_program_counter (
        .clk    (clk),
        .rst    (rst),
        .clk_en (pc_en),
        .pc_in  (next_pc),
        .pc_out (pc)
    );

endmodule
