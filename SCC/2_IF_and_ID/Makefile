# Compile + simulate + (optionally) open any testbench in this checkpoint,
# with one command instead of the multi-step iverilog/vvp/gtkwave sequence.
#
# Usage:
#   make list                    list every testbench found in testbenches/
#   make sim  TB=steer_pc_tb     compile + run (console PASS/FAIL only, no GTKWave)
#   make run  TB=steer_pc_tb     compile + run + open the resulting .vcd in GTKWave
#   make clean                   remove build artifacts (.out/.vvp/.vcd/.lx2)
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

.PHONY: list sim run clean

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
	echo "Opening $$latest in GTKWave..."; \
	cmd //c start "" gtkwave "$$latest"

clean:
	rm -f $(TB_DIR)/*.out $(TB_DIR)/*.vvp $(TB_DIR)/*.vcd $(TB_DIR)/*.lx2
