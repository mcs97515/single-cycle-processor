# CP1 — Top Level

- `scc_f26_top.v` — top-level module, class-agreed port list
- `scc.v` — SCC core skeleton
- `instruction_and_data.v` — memory module skeleton
- `scc_f26_top_tb.v` — top-level testbench (clock + 3-cycle reset demo)

## Run

```
iverilog -g2005 -o scc_tb.out scc_f26_top_tb.v scc_f26_top.v scc.v instruction_and_data.v
vvp scc_tb.out
gtkwave dump.vcd
```

`rst` releases after 3 clock edges, sim runs 10 more cycles, then finishes. All top-level and internal (`scc`/`memory`) signals are in the dump.
