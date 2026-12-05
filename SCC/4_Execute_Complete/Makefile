# Compile + simulate + (optionally) open any testbench in this checkpoint,
# with one command instead of the multi-step iverilog/vvp/gtkwave sequence.
#
# Usage:
#   make list                    list every testbench found in testbenches/
#   make sim  TB=steer_pc_tb     compile + run (console PASS/FAIL only, no GTKWave)
#   make run  TB=steer_pc_tb     compile + run + open the resulting .vcd in GTKWave
#                                (with testbenches/<TB>.gtkw's saved signals, if that file exists)
#   make clean                   remove build artifacts (.out/.vvp/.vcd/.lx2/emulator csvs)
#   make asm  ASM=path/to/prog.asm   assemble -> testbenches/prog.mem (+ prog.lst listing)
#   make emu  MEM=prog           run testbenches/prog.mem on the class emulator (headless, to HALT)
#                                -> testbenches/prog_emu_data.csv + prog_emu_mem.csv (expected results)
#   make ucode                   assemble the multiply microcode (microcode/mul_microcode.asm) with the
#                                class assembler -> testbenches/mul_microcode.mem (+ .lst), which
#                                microcode_rom.v loads with $readmemh (sims run in testbenches/).
#                                Re-run whenever mul_microcode.asm changes.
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

.PHONY: list sim run clean asm emu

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

ucode:
	$(PYTHON) $(ASSEMBLER) microcode/mul_microcode.asm $(ISA_JSON)
	mv -f output.mem $(TB_DIR)/mul_microcode.mem && mv -f output.lst $(TB_DIR)/mul_microcode.lst
	@echo "Wrote $(TB_DIR)/mul_microcode.mem and $(TB_DIR)/mul_microcode.lst (microcode ROM image)"

clean:
	rm -f $(TB_DIR)/*.out $(TB_DIR)/*.vvp $(TB_DIR)/*.vcd $(TB_DIR)/*.lx2 $(TB_DIR)/*_emu_*.csv $(TB_DIR)/*_emu.log

.PHONY: ucode
