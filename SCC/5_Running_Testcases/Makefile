# Compile + simulate + (optionally) open any testbench in this checkpoint,
# with one command instead of the multi-step iverilog/vvp/gtkwave sequence.
#
# Usage:
#   make list                    list every testbench found in testbenches/
#   make sim  TB=steer_pc_tb     compile + run (console PASS/FAIL only, no GTKWave)
#   make run  TB=steer_pc_tb     compile + run + open the resulting .vcd in GTKWave
#                                (with testbenches/<TB>.gtkw's saved signals, if that file exists)
#   make runl TB=steer_pc_tb     same as run, for Linux (Fedora etc.): starts gtkwave directly,
#                                detached, instead of Windows' cmd //c start
#   make clean                   remove build artifacts (.out/.vvp/.vcd/.lx2/emulator csvs)
#   make asm  ASM=path/to/prog.asm   assemble -> testbenches/prog.mem (+ prog.lst listing)
#   make emu  MEM=prog           run testbenches/prog.mem on the class emulator (headless, to HALT)
#                                -> testbenches/prog_emu_data.csv + prog_emu_mem.csv (expected results)
#   make ucode                   assemble the multiply microcode (microcode/mul_microcode.asm) with the
#                                class assembler -> testbenches/mul_microcode.mem (+ .lst), which
#                                microcode_rom.v loads with $readmemh (sims run in testbenches/).
#                                Re-run whenever mul_microcode.asm changes.
#   make prog ASM=path/to/prog.asm  run any group's program on our SCC to HALT and
#                                SelfCheck its memory dump against the class emulator
#
# asm/emu use the shared copies of the class toolchain at ../Assembler and
# ../Emulator (one copy for every checkpoint folder). The emulator is built
# with cargo on first use. It has to run from inside ../Emulator (it reads
# src/config.json by relative path and writes its csvs to its own cwd), so
# the .mem path is handed to it as an absolute Windows path via cygpath.
#
# Convention this relies on: every testbench is testbenches/<name>.v, and is
# compiled against every module in src/*.v. Icarus only elaborates whatever
# the testbench actually instantiates, so unrelated src/ files being on the
# command line is harmless -- nobody has to maintain a per-testbench file
# list by hand as new modules get added.
#
# GTKWave target detection: since testbenches don't all $dumpfile() to the
# same name (steer_pc_tb.v -> steer_pc_dump.vcd, scc_f26_top_tb.v ->
# dump.vcd, etc.), `run` just opens whichever .vcd in testbenches/ was
# written most recently -- i.e. the one the simulation you just ran produced.
#
# GTKWave is launched via `cmd //c start` (not a plain `gtkwave file &`) so it
# fully detaches from the console on Windows/Git-Bash -- a plain `&` here can
# leave GTKWave holding the console's input handle, which freezes the
# terminal (can't type, Ctrl+C doesn't work) until the GTKWave window is
# closed. `start` hands the process off to Windows properly instead.
#
# Copy this file as-is into any other checkpoint folder (3_..., 4_..., etc.)
# that follows the same src/ + testbenches/ layout -- nothing here is CP2-specific.
#
# -s $(TB) pins the simulation's top level to the testbench actually being
# run. Without it, iverilog auto-elaborates EVERY module in src/*.v that
# isn't instantiated by anything else as its own independent simulation
# root -- and scc_f26_top.v is exactly that (a standalone top instantiating
# scc + memory, never itself instantiated). That meant scc_f26_top was
# silently running alongside every testbench this whole time; it only
# became visible once memory.v started doing real $readmemh file I/O
# against its own default (unrelated) MEM_FILE, which testbenches/ doesn't
# have, producing a stray error interleaved with the real testbench output.

SRC_DIR  := src
TB_DIR    := testbenches
GEN      ?= 2012

SRC_FILES := $(wildcard $(SRC_DIR)/*.v)

# Shared class toolchain (see header)
PYTHON    ?= python
ASSEMBLER := ../Assembler/assembler.py
ISA_JSON  ?= ../Assembler/instructions.json
EMU_DIR   := ../Emulator
EMU_EXE   := $(EMU_DIR)/target/release/Class-ISA-Emulator.exe

.PHONY: list sim run runl clean asm emu

list:
	@echo "Available testbenches (run: make run TB=<name>):"
	@ls $(TB_DIR)/*_tb.v 2>/dev/null | xargs -n1 basename | sed 's/\.v$$//' | sed 's/^/  /'

sim:
ifndef TB
	$(error Usage: make sim TB=<testbench-name>  e.g. TB=steer_pc_tb -- run 'make list' to see options)
endif
	@test -f $(TB_DIR)/$(TB).v || (echo "No such testbench: $(TB_DIR)/$(TB).v"; exit 1)
	iverilog -g$(GEN) -s $(TB) -o $(TB_DIR)/$(TB).out $(TB_DIR)/$(TB).v $(SRC_FILES)
	cd $(TB_DIR) && vvp $(TB).out

run: sim
	@latest=$$(ls -t $(TB_DIR)/*.vcd 2>/dev/null | head -n1); \
	if [ -z "$$latest" ]; then \
		echo "No .vcd found in $(TB_DIR)/ after simulation -- does $(TB).v call \$$dumpfile/\$$dumpvars?"; \
		exit 1; \
	fi; \
	if [ -f $(TB_DIR)/$(TB).gtkw ]; then \
		echo "Opening $$latest in GTKWave with saved signals $(TB_DIR)/$(TB).gtkw..."; \
		cmd //c start "" gtkwave "$$latest" "$(TB_DIR)/$(TB).gtkw"; \
	else \
		echo "Opening $$latest in GTKWave..."; \
		cmd //c start "" gtkwave "$$latest"; \
	fi

# Linux version of run. GTKWave is started in its own session (setsid) with
# its output thrown away, so it does not hold the terminal; the shell prompt
# comes back right away and closing the terminal leaves GTKWave open.
# Install it with: sudo dnf install gtkwave  (Fedora)  or  sudo apt install gtkwave
runl: sim
	@command -v gtkwave >/dev/null 2>&1 || { echo "gtkwave not found -- install it (Fedora: sudo dnf install gtkwave)"; exit 1; }
	@latest=$$(ls -t $(TB_DIR)/*.vcd 2>/dev/null | head -n1); \
	if [ -z "$$latest" ]; then \
		echo "No .vcd found in $(TB_DIR)/ after simulation -- does $(TB).v call \$$dumpfile/\$$dumpvars?"; \
		exit 1; \
	fi; \
	if [ -f $(TB_DIR)/$(TB).gtkw ]; then \
		echo "Opening $$latest in GTKWave with saved signals $(TB_DIR)/$(TB).gtkw..."; \
		setsid -f gtkwave "$$latest" "$(TB_DIR)/$(TB).gtkw" >/dev/null 2>&1 < /dev/null; \
	else \
		echo "Opening $$latest in GTKWave..."; \
		setsid -f gtkwave "$$latest" >/dev/null 2>&1 < /dev/null; \
	fi

# The assembler always writes output.mem/output.lst into its cwd; rename
# them after the source file so every program keeps its own .mem.
asm:
ifndef ASM
	$(error Usage: make asm ASM=path/to/prog.asm)
endif
	@test -f $(ASM) || (echo "No such file: $(ASM)"; exit 1)
	$(PYTHON) $(ASSEMBLER) $(ASM) $(ISA_JSON)
	@name=$$(basename $(ASM) .asm); \
	mv -f output.mem $(TB_DIR)/$$name.mem && mv -f output.lst $(TB_DIR)/$$name.lst && \
	echo "Wrote $(TB_DIR)/$$name.mem and $(TB_DIR)/$$name.lst"

$(EMU_EXE): $(wildcard $(EMU_DIR)/src/*) $(EMU_DIR)/Cargo.toml
	cd $(EMU_DIR) && cargo build --release

emu: $(EMU_EXE)
ifndef MEM
	$(error Usage: make emu MEM=<name>  (runs $(TB_DIR)/<name>.mem; make asm first))
endif
	@test -f $(TB_DIR)/$(MEM).mem || (echo "No such file: $(TB_DIR)/$(MEM).mem -- run make asm first"; exit 1)
	@mem=$$(cygpath -m "$$(pwd)/$(TB_DIR)/$(MEM).mem"); \
	log=$$(pwd)/$(TB_DIR)/$(MEM)_emu.log; \
	echo "Running $(TB_DIR)/$(MEM).mem on the emulator..."; \
	if ! (cd $(EMU_DIR) && ./target/release/Class-ISA-Emulator.exe "$$mem" -h > "$$log" 2>&1 < /dev/null); then \
		echo "Emulator FAILED -- output:"; cat "$$log"; exit 1; \
	fi; \
	rm -f "$$log"
	mv -f $(EMU_DIR)/dataoutput.csv $(TB_DIR)/$(MEM)_emu_data.csv
	mv -f $(EMU_DIR)/memoutput.csv  $(TB_DIR)/$(MEM)_emu_mem.csv
	@echo "Emulator done: $(TB_DIR)/$(MEM)_emu_data.csv (nonzero memory) and $(TB_DIR)/$(MEM)_emu_mem.csv (full dump)"

# Run any assembly program (ours or another group's) on our SCC and check it:
#   assemble -> run on scc_f26_top with run_program_tb until HALT (scc_out.txt)
#   -> run the class emulator -> SelfChecker compares the two memory dumps.
# The emulator runs with 64 KB of memory (its default config is 16 KB, too
# small for programs with data above 0x4000). That config is generated in
# testbenches/emu64/ so the shared ../Emulator is not changed.
SELFCHECK := ../SelfChecker/SelfChecker.py

prog: $(EMU_EXE)
ifndef ASM
	$(error Usage: make prog ASM=path/to/prog.asm)
endif
	@test -f $(ASM) || (echo "No such file: $(ASM)"; exit 1)
	$(PYTHON) $(ASSEMBLER) $(ASM) $(ISA_JSON)
	@name=$$(basename $$(dirname $(ASM)))_$$(basename $(ASM) .asm); P=$(TB_DIR)/progs; mkdir -p $$P; \
	mv -f output.mem $$P/$$name.mem && mv -f output.lst $$P/$$name.lst; \
	iverilog -g$(GEN) -s run_program_tb -P"run_program_tb.MEM_FILE=\"progs/$$name.mem\"" \
		-o $$P/run_$$name.out $(TB_DIR)/run_program_tb.v $(SRC_FILES) || exit 1; \
	(cd $(TB_DIR) && vvp -n progs/run_$$name.out) | grep -v "VCD info" || exit 1; \
	mv -f $(TB_DIR)/scc_out.txt $$P/$${name}_scc_out.txt; \
	mkdir -p $(TB_DIR)/emu64/src; \
	sed 's/"memory": *[0-9]*/"memory": 65536/' $(EMU_DIR)/src/config.json > $(TB_DIR)/emu64/src/config.json; \
	exe=$$(cygpath -m "$$(pwd)/$(EMU_EXE)"); mem=$$(cygpath -m "$$(pwd)/$$P/$$name.mem"); \
	(cd $(TB_DIR)/emu64 && "$$exe" "$$mem" -h > emu.log 2>&1 < /dev/null) || (echo "Emulator FAILED"; cat $(TB_DIR)/emu64/emu.log; exit 1); \
	mv -f $(TB_DIR)/emu64/memoutput.csv $$P/$${name}_emu_mem.csv; rm -f $(TB_DIR)/emu64/dataoutput.csv; \
	echo "SelfChecker: $$P/$${name}_scc_out.txt vs $$P/$${name}_emu_mem.csv"; \
	$(PYTHON) $(SELFCHECK) -s $$P/$${name}_scc_out.txt -v $$P/$${name}_emu_mem.csv | tail -2

ucode:
	$(PYTHON) $(ASSEMBLER) microcode/mul_microcode.asm $(ISA_JSON)
	mv -f output.mem $(TB_DIR)/mul_microcode.mem && mv -f output.lst $(TB_DIR)/mul_microcode.lst
	@echo "Wrote $(TB_DIR)/mul_microcode.mem and $(TB_DIR)/mul_microcode.lst (microcode ROM image)"

clean:
	rm -f $(TB_DIR)/*.out $(TB_DIR)/*.vvp $(TB_DIR)/*.vcd $(TB_DIR)/*.lx2 $(TB_DIR)/*_emu_*.csv $(TB_DIR)/*_emu.log
	rm -f $(TB_DIR)/scc_out.txt $(TB_DIR)/*_scc_out.txt
	rm -rf $(TB_DIR)/emu64

.PHONY: ucode prog
