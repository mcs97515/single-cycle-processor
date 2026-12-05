// Branch predictor (IF stage).
//
// What: finds unconditional branches (B) before they execute and gives their
// target.
// Why: a B is always taken, so it can be followed in IF without waiting for
// the rest of the datapath. A B at PC+4 is skipped without taking a cycle.
// How: IF reads two words each cycle, the current one at PC and the next one
// at PC+4 from the second instruction port. A word is a B when bits 31-25
// are 1100000.
//   Look-ahead: when the word at PC+4 is a B, the next PC is its target,
//   (PC+4) plus its offset. That B never becomes the current instruction.
//   Fallback: when the current word is a B (for example the program starts
//   on one, or a branch lands on one), the next PC is PC plus its offset.
// steer_branch lets a taken B.cond override this prediction, because a B at
// PC+4 is not on the taken path.

module branch_predict (
    input      [31:0] pc,                 // current PC
    input      [31:0] instruction,        // word at PC
    input      [31:0] next_instruction,   // word at PC+4
    output     [31:0] prefetch_addr,      // PC+4, address for the second port
    output reg        predict_taken,      // a B at PC or PC+4: take it now
    output     [31:0] predict_target      // target of that B
);

    reg        cur_is_b;      // current word is a B
    reg        next_is_b;     // word at PC+4 is a B
    reg [31:0] cur_offset;    // sign-extended offsets of the two words
    reg [31:0] next_offset;
    wire [31:0] cur_target;
    wire [31:0] next_target;

    always @(*) begin
        cur_is_b      = (instruction[31:25] == 7'b1100000);
        next_is_b     = (next_instruction[31:25] == 7'b1100000);
        cur_offset    = {{16{instruction[15]}}, instruction[15:0]};
        next_offset   = {{16{next_instruction[15]}}, next_instruction[15:0]};
        predict_taken = cur_is_b | next_is_b;
    end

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

    // A B in the current slot wins over a B at PC+4.
    mux2 u_target_mux (
        .in0 (next_target),
        .in1 (cur_target),
        .sel (cur_is_b),
        .out (predict_target)
    );

endmodule
