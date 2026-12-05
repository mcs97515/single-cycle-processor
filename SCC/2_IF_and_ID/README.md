# CP2 — IF and ID

## Layout

```
src/
  adder.v                 adder (a + b = sum)
  mux2.v                  2:1 mux
  program_counter.v       PC register (clk/rst/clk_en, no decision logic)
  steer_pc.v              picks PC+4 vs. branch_target -> pc_in (see CONVENTIONS.md)
  steer_branch.v          computes branch_target = pc + imm and branching, from is_branch (see CONVENTIONS.md)
  decode.v                ID stage: field extraction (dest_reg/op1_reg/op2_reg/condition/imm)
                           + control signals (is_load/is_store/is_alu_reg/is_alu_imm/
                           is_branch_uncond/is_branch_cond/is_halt, reg_write_en/mem_read_en/
                           mem_write_en/alu_src_imm/set_flags/alu_op) (owner: Uche)
  register_file.v         16 registers, 2 combinational read ports + 1 synchronous write port,
                           R14/XZR hardwired to 0 and write-blocked (owner: TBD -- see Status)
  Instruction_and_Data.v  memory module: $readmemh load + word-indexed read/write (owner: Kai)
  scc.v                   SCC core -- IF (PC/steer_pc/steer_branch) + ID (decode/register_file)
                           wired; EXE/MEM/WB still stubbed (owners: Uche, Aidan, Michael)
  scc_f26_top.v           top-level wiring; takes a MEM_FILE parameter (default "output.mem")
                           so a testbench can load its own program without editing this file
testbenches/
  mux2_adder_tb.v          unit tests for adder + mux2
  steer_pc_tb.v            integration test: program_counter + steer_pc (reset, sequential fetch, branch)
  steer_branch_tb.v        integration test: steer_branch + steer_pc + program_counter (combinational checks, then full reset -> sequential -> branch -> resumed sequential)
  scc_if_tb.v              IF-stage integration test through scc.v (reset, sequential fetch, clk_en hold)
  scc_branch_tb.v          IF + branch integration test through scc.v, driving real encoded instruction words
  decode_tb.v              decode.v unit tests -- fields + control signals across every CP2 instruction category
  register_file_tb.v       register_file.v unit tests -- read/write, R14/XZR block, write-enable gating
  memory_tb.v              Instruction_and_Data.v unit tests -- instruction/data reads, write + read-back, unclocked-write rejection
  test.mem                 small hand-written memory image used by memory_tb.v
  cp2_demo_tb.v            the CP2 checkpoint demo -- see "CP2 demo" below
  cp2_demo.mem             the CP2 demo's test program
  scc_f26_top_tb.v         top-level testbench, carried from CP1
```

File naming: anything prefixed `steer_` (e.g. `steer_pc.v`) is a small combinational module that decides "which value flows forward" for one specific datapath question, built out of `src/` primitives. See `../CONVENTIONS.md`.

**Naming note:** the memory file/module went `Instruction_and_Data.v` (CP1) -> `memory.v` -> back to `Instruction_and_Data.v` (9/16/2026, team decision) to match the class's original CP1 file name. If you have an old `memory.v` still sitting in `src/`, delete it -- `Instruction_and_Data.v` is the current, correct copy.

## Status

- `adder`, `mux2`: done, unit-tested.
- `program_counter`: done — reset takes priority over `clk_en` (checked first in the always block).
- `steer_pc`: done, unit-tested against `program_counter` in `steer_pc_tb.v` (reset -> sequential -> branch -> resumed sequential).
- `steer_branch`: done, unit-tested in `steer_branch_tb.v` — combinational checks (branch_target/branching forced to 0 when not branching, computed as pc+imm when branching) plus integration through `steer_pc` + `program_counter` (reset -> sequential -> branch -> resumed sequential).
- `decode`: done for CP2's required scope — field extraction plus real control signals for Load, Store, ALU register-to-register, ALU immediate, unconditional branch, and conditional branch (the six categories CP2's handout names), unit-tested in `decode_tb.v` (89/89). The Special-instruction group (MOV/MOVT/MOVF/SAVF/CLR/SET/LSL/LSR/PUSH/POP/register-MOV) isn't classified yet — not required for CP2, flagged as follow-up work toward the complete ISA.
- `register_file`: done — 16 registers, R14/XZR hardwired to read 0 and blocks writes, unit-tested in `register_file_tb.v` (9/9). Wired into `scc.v` (reads `op1_reg`/`op2_reg`, writes on `dest_reg`/`reg_write_en` from `decode`), but `write_data` is tied to a placeholder 0 — there's no ALU/EXE stage yet, and CP2's handout says "no execution has to happen," so that's expected, not a gap. **No role currently owns this file long-term** — worth a team decision.
- `Instruction_and_Data` (memory): done — `$readmemh` load, word-indexed reads (gated by `inst_mem_en`/`data_mem_rd_en`), synchronous write, unit-tested in `memory_tb.v` (10/10). The halt-dump (SelfChecker-compatible output file) is CP4/CP5 work, not needed yet.
- `scc.v`: IF (`program_counter`/`steer_pc`/`steer_branch`) and ID (`decode`/`register_file`) are wired and tested end-to-end — `scc_if_tb.v` (7/7), `scc_branch_tb.v` (8/8, real encoded instruction words including a forward and a backward branch). EXE/MEM/WB are still CP3/CP4 work.
- `scc_f26_top.v`: full top-level integration (IF + ID + memory together) compiles and runs clean with a real `$readmemh`-loaded program.

## CP2 demo (`cp2_demo_tb.v`)

This is the checkpoint's actual demo testbench, built to match the class handout's requirements directly: reset held for 3 clocks, then one instruction fetched+decoded per clock, PC incrementing by 4 by default, covering a selection across the ISA — Load, Store, ALU register-to-register, ALU immediate, unconditional branch, and conditional branch (plus a trailing HALT). The program (`cp2_demo.mem`) is:

```
0x00  LOAD    dest=5,  ptr=9,  offset=0x30
0x04  STOR    src=6,   ptr=10, offset=0x40
0x08  ADD     (register form) dest=7, op1=1, op2=2
0x0C  ADD     (immediate form) dest=8, op1=3, imm=0x64
0x10  B       (unconditional), imm=0x8   -> branch_target = 0x18
0x14  (poison word -- only reachable if the branch above fails to redirect the PC)
0x18  B.cond  (EQ), imm=0x4              -> branch_target = 0x1C
0x1C  HALT
```

The unconditional branch genuinely redirects the PC — `imm=0x8` makes `branch_target` (`pc+imm`) land on `0x18`, not the `0x14` the default PC+4 step would reach. The `0x14` slot holds a deliberately obvious poison instruction (`23E00BAD`, decodes as `ADD R15, R0, #0xBAD`) that's only ever fetched if `steer_branch`/`steer_pc`/the branch mux regress to plain PC+4; the next check block (expecting `PC=0x18` and `B.cond`'s real encoding) is what actually proves the redirect worked, and would fail loudly — with the poison word visible in both the console log and `instr_ascii` — if it didn't. `B.cond` keeps the old "`imm` lands on the same address PC+4 would anyway" trick, so there's still one branch in the mix that's a same-target-as-fallthrough case for contrast against the real redirect. 64/64 automated checks (PC stepping, raw instruction word, and every relevant `decode` control signal per instruction) — run it with `make run TB=cp2_demo_tb`.

For stepping through it visually in GTKWave, there's also an `instr_ascii` signal in the testbench — a live, combinational mnemonic (e.g. `"LOAD R5,[R9+0x30]"`) built from `decode`'s own outputs, not hardcoded per address, so it tracks correctly for any program. Drag it into the signal view, then right-click the trace → **Data Format → ASCII** to read it as text instead of hex while scrubbing.

## Run

**Preferred: `Makefile`** — one command compiles a testbench against every module in `src/`, runs it, and (for `run`) opens the resulting waveform in GTKWave. No need to hand-track which `src/` files a given testbench needs — Icarus only elaborates what's actually instantiated, so listing every `src/*.v` file is harmless.

```
make list                    # see every testbench in testbenches/
make sim TB=steer_pc_tb      # compile + run, console PASS/FAIL only
make run TB=steer_pc_tb      # compile + run + open the .vcd in GTKWave
make clean                   # remove .out/.vvp/.vcd/.lx2 build artifacts
```

`sim`/`run` pass `-s $(TB)` to `iverilog`, pinning elaboration to the testbench you're actually running. Without it, Icarus auto-elaborates *every* module in `src/` that nothing else instantiates as its own independent simulation root — and `scc_f26_top.v` is exactly that (a complete standalone top instantiating `scc` + `Instruction_and_Data`), so it was silently running alongside every other testbench until this was added. Harmless while `Instruction_and_Data.v` was a stub; it started throwing a stray `$readmemh` error once that module did real file I/O against its own unrelated default `MEM_FILE`.

`run` opens whichever `.vcd` in `testbenches/` was written most recently (i.e. the one the simulation you just ran produced) — every testbench `$dumpfile()`s to its own `<name>_dump.vcd` (`mux2_adder_dump.vcd`, `steer_pc_dump.vcd`, `cp2_demo_dump.vcd`, `decode_dump.vcd`, `scc_f26_top_dump.vcd`, etc.), so this sidesteps needing a shared naming convention. **If you ever add a new `*_tb.v` without a `$dumpfile`/`$dumpvars` call in its `initial` block, `run` won't error — it'll silently reopen whatever stale `.vcd` is already lying around from a previous run instead**, which is exactly what happened with `decode_tb.v` for a while (it had no dump call at all, so `make run TB=decode_tb` was quietly reopening `scc_f26_top_tb`'s old `dump.vcd`). Both `decode_tb.v` and `scc_f26_top_tb.v` (the latter was still hardcoded to plain `dump.vcd`) have since been fixed to dump to their own names — make sure any new testbench does the same. If a testbench needs a different Icarus generation than the default (`-g2012`), override it: `make run TB=scc_f26_top_tb GEN=2005`.

**Important — don't run `make clean` right after `make run`.** `run` launches GTKWave in the background and returns your prompt immediately, before the GTKWave window has actually finished starting up and loading the file. If you run `make clean` right away, it can delete the `.vcd` out from under GTKWave before it gets there, and GTKWave will report `Error opening .vcd file: No such file or directory`. Wait for the GTKWave window to actually open and load the waveform first, look at what you need, close it, and only then run `make clean`.

This `Makefile` is not CP2-specific — it only assumes a `src/` + `testbenches/` layout, so it can be copied as-is into `3_Prefetch_BranchPred_Exe3/`, `4_Execute_Complete/`, etc. once those checkpoints have testbenches of their own.

**Manual equivalent**, if you want to see what `make` is doing under the hood or don't have `make` set up:
```
cd src
iverilog -g2012 -s cp2_demo_tb -o ../testbenches/cp2_demo_tb.out ../testbenches/cp2_demo_tb.v adder.v mux2.v program_counter.v steer_pc.v steer_branch.v decode.v register_file.v scc.v scc_f26_top.v Instruction_and_Data.v
cd ../testbenches
vvp cp2_demo_tb.out
gtkwave cp2_demo_dump.vcd
```

`vvp` prints PASS/FAIL for each check to the console. In GTKWave, add the signals you care about from the SST pane on the left (drag them into the signal view, or select all and click "Insert"), then use the zoom-to-fit button so the whole run is visible. For `steer_pc_tb`, you should see `pc` hold at 0 while `rst` is high, then step by 4 each rising edge, then jump to `branch_target` (0x400) the cycle `branching` goes high, then resume stepping by 4 from there. For `cp2_demo_tb`, see the "CP2 demo" section above.

Top-level (`scc_f26_top_tb`, carried from CP1): `make run TB=scc_f26_top_tb`.

`steer_branch`: `make run TB=steer_branch_tb`.

CP2 demo: `make run TB=cp2_demo_tb`.

### Windows setup note

If `make` isn't recognized at all, install it (e.g. `winget install -e --id GnuWin32.Make`) and open a **new** terminal window afterward — PATH changes don't reach terminals that were already open, and VS Code's integrated terminal specifically needs VS Code itself fully restarted (not just a new terminal tab) to pick up an updated PATH.

If `make` runs but recipes fail with errors like `'test' is not recognized`, `rm` failing, or `ls`/`sed`/`xargs` not found, that means `make` is falling back to `cmd.exe` as its shell instead of a POSIX one. Add Git's Unix tools to PATH so `make` finds a real shell (`sh.exe`) and the coreutils these recipes use:
```powershell
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\Program Files\Git\usr\bin", "User")
```
(adjust the path if Git for Windows is installed somewhere else on your machine), then open a new terminal and try again.
