// Branch steering (IF stage).
//
// What: decides whether the PC is redirected and where to.
// Why: there are two sources of a redirect, and they can both be active.
// How: a taken B.cond (from branch_resolve) goes to PC plus decode's
// immediate. A predicted B (from branch_predict) goes to the predicted
// target. The B.cond wins, because when it is taken the word at PC+4 is not
// on the taken path. With neither, branching is 0 and steer_pc uses PC+4.

module steer_branch (
    input      [31:0] pc,
    input      [31:0] imm,              // B.cond offset from decode
    input             cond_taken,
    input             predict_taken,
    input      [31:0] predict_target,
    output reg [31:0] branch_target,
    output reg        branching
);

    always @(*) begin
        if (cond_taken) begin
            branching     = 1'b1;
            branch_target = pc + imm;
        end else if (predict_taken) begin
            branching     = 1'b1;
            branch_target = predict_target;
        end else begin
            branching     = 1'b0;
            branch_target = 32'd0;
        end
    end

endmodule
