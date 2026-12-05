// MAIN FILE - BRANCH PREDICTOR (IF stage, with prefetch)
//
// IF reads two words every cycle: the current instruction at PC (main
// instruction port) and the next one at PC+4 (second instruction port,
// prefetch_addr). Unconditional B (bits 31-25 = 1100000) is predicted
// taken straight from these raw words -- it never goes through decode's
// controls, the ALU, the flags, or branch_resolve:
//
//   Look-ahead (zero-cycle): if the word at PC+4 is a B, the next PC is that
//     B's target, (PC+4) + sext(imm16). The B is skipped entirely -- it is
//     never fetched as the current instruction and costs no cycle.
//   Fallback (one cycle): if the current word itself is a B (execution
//     landed on it directly, e.g. a branch target or address 0), the next PC
//     is pc + sext(imm16).
//
// steer_branch gives a taken B.cond in the current slot priority over the
// look-ahead (the B at PC+4 isn't on the taken path then), and HALT stops
// the PC through fetch_enable regardless.

module branch_predict (
    input  [31:0] pc,
    input  [31:0] instruction,        // word at pc
    input  [31:0] next_instruction,   // word at pc + 4 (prefetch)
    output [31:0] prefetch_addr,      // pc + 4 -> second instruction port
    output        predict_taken,
    output [31:0] predict_target
);

    wire        cur_is_b  = (instruction[31:25]      == 7'b1100000);
    wire        next_is_b = (next_instruction[31:25] == 7'b1100000);
    wire [31:0] cur_offset  = {{16{instruction[15]}},      instruction[15:0]};
    wire [31:0] next_offset = {{16{next_instruction[15]}}, next_instruction[15:0]};
    wire [31:0] cur_target;
    wire [31:0] next_target;

    adder u_prefetch_adder (
        .a   (pc),
        .b   (32'd4),
        .sum (prefetch_addr)
    );

    adder u_cur_target_adder (
        .a   (pc),
        .b   (cur_offset),
        .sum (cur_target)
    );

    adder u_next_target_adder (
        .a   (prefetch_addr),
        .b   (next_offset),
        .sum (next_target)
    );

    assign predict_taken  = cur_is_b | next_is_b;

    mux2 u_target_mux (
        .in0 (next_target),
        .in1 (cur_target),
        .sel (cur_is_b),
        .out (predict_target)
    );

endmodule
