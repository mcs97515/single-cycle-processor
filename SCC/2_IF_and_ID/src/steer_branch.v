//Module to steer the next PC value based on whether a branch is taken or not
//If is_branch = 1, the next PC will be the branch target, otherwise it will be PC + 4

module steer_branch(
    input [31:0] pc,
    input [31:0] imm,
    input  is_branch,
    output reg [31:0] branch_target,
    output reg branching
);

always @(*) begin
    if (is_branch) begin 
        branching = 1'b1;
        branch_target = pc + imm;
    end else begin 
        branching = 1'b0;
        branch_target = 32'd0;
    end

end

endmodule