# File naming convention

Steering/glue modules — combinational logic that composes primitives to decide "which value flows forward" for one specific datapath question (e.g. `steer_pc`: picks PC+4 vs. branch target) — get a `steer_` filename prefix. The module name matches the filename.

- `steer_pc.v` / `module steer_pc` — picks the next PC value (PC+4 vs. branch_target).
- Expect more of these as IF/ID/EXE grow: ALU operand select, register-file write-data select, sign-extend + steer, etc. Name them `steer_<what it picks>.v`.

Everything else keeps a plain descriptive filename — primitives (`adder.v`, `mux2.v`), state (`program_counter.v`), memory (`instruction_and_data.v`), and top-level wiring (`scc.v`, `scc_f26_top.v`) don't need a prefix; their names already say what they are.

Rule of thumb for whether something is a `steer_` module: it answers one specific "what value goes where" question and is small enough to unit-test on its own (see `2_IF_and_ID/testbenches/steer_pc_tb.v` for the pattern — instantiate the steer module alongside the state it feeds and walk it through reset / normal operation / the decision case).

This applies across all checkpoints, not just the current one.

# Top-level files are structural only

`scc.v` and `scc_f26_top.v` only instantiate submodules and connect them with wires. They contain no `always` blocks, no `assign` statements, and no `output reg` ports (CP2 feedback). Any new logic or state, even a single inverter or a stub, goes in its own module under `src/` (see `fetch_enable.v`, `commit_gate.v` and `error_flags.v` in CP3). Tying a submodule *input* to a constant in a port connection (e.g. `.write_data(32'h0)`) is fine.
