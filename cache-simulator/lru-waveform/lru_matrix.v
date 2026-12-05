// True-LRU state for ONE cache set, N ways, using the pairwise (matrix) method.
// Stored bit for each pair i<j: 1 = way i was used more recently than way j.
// N(N-1)/2 bits: 1 (2-way), 6 (4-way), 28 (8-way).
module lru_matrix #(parameter N = 4) (
  input              clk,
  input              rst,
  input              access,   // this set was hit or filled this cycle
  input      [N-1:0] used,     // one-hot: the way that was hit or filled
  output reg [N-1:0] victim    // one-hot: the least recently used way
);
  localparam B = N*(N-1)/2;
  reg [B-1:0] M;

  // Position of pair (i,j), i<j, in the packed vector M
  function integer idx(input integer i, input integer j);
    idx = i*N - (i*(i+1))/2 + (j - i - 1);
  endfunction

  integer i, j;

  // Update: the used way becomes newer than every other way.
  // Pairs that do not involve the used way keep their value.
  always @(posedge clk) begin
    if (rst)
      M <= {B{1'b1}};                       // legal start order: way 0 newest ... way N-1 oldest
    else if (access)
      for (i = 0; i < N; i = i + 1)
        for (j = i + 1; j < N; j = j + 1)
          M[idx(i,j)] <= used[i] | (M[idx(i,j)] & ~used[j]);
  end

  // Victim: the way that is older than every other way (AND of N-1 literals).
  always @* begin
    for (i = 0; i < N; i = i + 1) begin
      victim[i] = 1'b1;
      for (j = 0; j < N; j = j + 1)
        if (j != i)
          victim[i] = victim[i] & ((i < j) ? ~M[idx(i,j)] : M[idx(j,i)]);
    end
  end
endmodule
