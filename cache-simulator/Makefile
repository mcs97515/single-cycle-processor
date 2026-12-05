# Compiler/Debugger options
CC=gcc
DEBUGGER=gdb
CFLAGS=-Wall

# Source and executable names
FILE=cache
EXE=$(FILE).out

# If the first argument is "run"...
ifeq (run,$(firstword $(MAKECMDGOALS)))
  # use the first as argument for gunzip, making sure to set a default of 'art'
  ifeq (,$(word 2, $(MAKECMDGOALS)))
  	TRACE := art
  else
	TRACE := $(word 2, $(MAKECMDGOALS))
  endif
  # use the rest as arguments for cachesim
  CACHE_ARGS := $(wordlist 3,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))
  # ...and turn them into do-nothing targets
  $(eval $(sort $(wordlist 2,$(words $(MAKECMDGOALS)),$(MAKECMDGOALS))):;@:)
endif

build:
	$(CC) $(CFLAGS) $(FILE).c -o $(EXE)

run: build
	gunzip -c traces/$(TRACE).trace.gz | ./$(EXE) $(CACHE_ARGS)

debug: build
	$(DEBUGGER) $(EXE)

clean:
	rm -rf $(EXE)

# ------------------------------------------------------------------------------
# Project sweep (spec: "Full project - required runs")
#
# Run the three stages in order for each trace (art, mcf, swim). After each
# stage, pick the winners by ELAPSED TIME (not cycles) and pass them to the next:
#
#   make sweep-base  T=art               Stages 1-3: no cache, default, cache sizes
#   make sweep-assoc T=art S1=32 S2=64   Stage 4: 2/4/8-way on the best two sizes
#   make sweep-block T=art S=32 A=4      Stage 5: 32/64/128 B blocks on the best config
#
# Everything is at the 2 GHz base clock. Output is printed and also saved to
# results/<trace>_<stage>.txt for copying into the spreadsheet.
# ------------------------------------------------------------------------------

T ?= art
OUT = results/$(T)_$@.txt

# $(call sim,<flags>): run one simulation on trace $(T), labeled, appended to $(OUT)
sim = echo "=== $(T) $(1)" | tee -a $(OUT); gunzip -c traces/$(T).trace.gz | ./$(EXE) $(1) | tee -a $(OUT)

# Start a stage's results file fresh
start = mkdir -p results; rm -f $(OUT)

# Stages 1-3. Block size stays 16 B and MP 30 (no block-size adder).
# The 16 KB size run is the same as the default run, so it is not repeated.
sweep-base: build
	@$(start)
	@$(call sim,-s 0 -mp 30)
	@$(call sim,-s 16 -a 1 -l 16 -mp 30)
	@$(call sim,-s 32 -a 1 -l 16 -mp 30)
	@$(call sim,-s 64 -a 1 -l 16 -mp 30)
	@$(call sim,-s 128 -a 1 -l 16 -mp 30)

# Stage 4. S1 and S2 are the two fastest sizes from sweep-base.
sweep-assoc: build
	@test -n "$(S1)" -a -n "$(S2)" || { echo "Usage: make sweep-assoc T=<trace> S1=<KB> S2=<KB>"; exit 1; }
	@$(start)
	@$(call sim,-s $(S1) -a 2 -l 16 -mp 30)
	@$(call sim,-s $(S1) -a 4 -l 16 -mp 30)
	@$(call sim,-s $(S1) -a 8 -l 16 -mp 30)
	@$(call sim,-s $(S2) -a 2 -l 16 -mp 30)
	@$(call sim,-s $(S2) -a 4 -l 16 -mp 30)
	@$(call sim,-s $(S2) -a 8 -l 16 -mp 30)

# Stage 5. S and A are the fastest size/associativity from sweep-assoc
# (A=1 if direct mapped still won). MP includes the block-size adder:
# 32 B +2, 64 B +6, 128 B +12.
sweep-block: build
	@test -n "$(S)" -a -n "$(A)" || { echo "Usage: make sweep-block T=<trace> S=<KB> A=<ways>"; exit 1; }
	@$(start)
	@$(call sim,-s $(S) -a $(A) -l 32 -mp 32)
	@$(call sim,-s $(S) -a $(A) -l 64 -mp 36)
	@$(call sim,-s $(S) -a $(A) -l 128 -mp 42)

# Checkpoint 1: rerun the project doc's five examples and compare each value
# against the expected results
cp1: build
	@sh cp1_check.sh

# Unit tests: small hand-written traces (traces/unit_*.trace.gz) for single
# behaviors (set conflict, dirty eviction, block offset, LRU order) and the
# input checks, each compared against hand-computed counts
tests: build
	@sh tests_check.sh

.PHONY: build run debug clean sweep-base sweep-assoc sweep-block cp1 tests
