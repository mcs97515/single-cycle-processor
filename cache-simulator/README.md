# L1 Data Cache Simulator

An L1 data-cache simulator in C for the CSEE 4290 Cache Simulator Project. It uses write-allocate, write-back caching with LRU replacement. It reads a memory trace and reports execution time (in cycles and elapsed ns), miss rates, CPI, AMAT, dirty evictions, and load/store hits and misses.

Requires gcc and make.

## Running it

```
make -- run <trace> -s <KB> -a <ways> -l <block bytes> -mp <miss penalty> [-cr <GHz>]
```

The `--` after `make` matters: it keeps the simulator's arguments from being passed to `make` itself.

- `<trace>` is one of `art`, `mcf`, `swim` or `test` (the doc's 7-line sample) in `traces/`.
- `-s 0` simulates no cache: every load takes the miss penalty, and every store takes 2 cycles in the write buffer.
- `-cr` sets the clock rate (2 GHz by default). Elapsed time adds the clock-period adders for cache size (32 KB +5%, 64 KB +10%, 128 KB +15%) and associativity (2-way +5%, 4-way +7.5%, 8-way +10%).
- The block-size miss-penalty adder is not applied automatically. Pass it in `-mp` (30 base: 32 B → 32, 64 B → 36, 128 B → 42).
- Unsupported values are rejected with an error and exit status 1: sizes other than 0/16/32/64/128 KB, associativity other than 1/2/4/8, block sizes other than 16/32/64/128 B, and a miss penalty or clock rate of 0 or less.

Without `make`: `gunzip -c traces/art.trace.gz | ./cache.out -s 32 -a 4 -l 32 -mp 30`

## Checkpoint 1

```
make cp1
```

This reruns the five examples from the project doc and compares every reported value against the doc's expected results (`cp1_check.sh`). All 53 values match.

## Unit tests

```
make tests
```

This runs `tests_check.sh`: six small hand-written traces in `traces/` (`unit_*.trace.gz`), each checking one behavior against hand-computed counts, plus the input checks:

- `unit_conflict`: two blocks in one set; direct mapped misses every time, 2-way keeps both.
- `unit_dirty` / `unit_clean`: evicting a dirty line costs the extra 2 cycles; a clean one does not.
- `unit_block`: accesses inside one 16 B block miss once, then hit.
- `unit_lru4` / `unit_lru8`: access orders where LRU and FIFO give different hit counts in 4- and 8-way sets.
- Unsupported `-s`, `-a`, `-l` and `-mp` values must print an error and exit with status 1.

All 31 values match. The last run is saved in `results/tests_check.txt`.

## Project sweep

`make sweep-base`, `sweep-assoc` and `sweep-block` run the required project runs for one trace, saving the output to `results/`. See the comments in the `Makefile` for usage.

## LRU in hardware

`lru-waveform/lru_matrix.v` is a Verilog version of the true-LRU replacement policy for one cache set, using the pairwise (matrix) method: one bit per pair of ways, so 1 bit for 2-way, 6 for 4-way and 28 for 8-way. `tb_lru4.v` is its testbench.

```
cd lru-waveform
iverilog -o tb_lru4.out tb_lru4.v lru_matrix.v
vvp tb_lru4.out
```

## Report

`Cache_Simulator_Report.odt` is the final project report.
