#!/bin/sh
# Unit tests: small hand-written traces in traces/unit_*.trace.gz, each checking
# one behavior of the simulator against hand-computed counts, plus the input
# checks. Run with `make tests`. All runs use 16 KB, 16 B blocks and MP 30, and
# every access has IC = 1, so cycles = accesses + misses * 30 + dirty evictions * 2.

PASS=0
FAIL=0

# run <trace> <flags...>: simulate traces/<trace>.trace.gz and keep the output
run() {
  trace=$1; shift
  echo ""
  echo "=== $trace $*"
  OUTPUT=$(gunzip -c traces/$trace.trace.gz | ./cache.out "$@")
}

# value <name>: the number printed after <name> in the results, e.g. "load_hits"
value() {
  echo "$OUTPUT" | awk -v key="$1" '
    { sub(/^\t/, "") }
    index($0, key " ") == 1 { rest = substr($0, length(key) + 2); split(rest, f, " "); print f[1]; exit }'
}

# check <name> <expected> [<actual>]: compare one value and print a row
check() {
  actual=${3:-$(value "$1")}
  if [ "$actual" = "$2" ]; then mark="ok"; PASS=$((PASS + 1)); else mark="MISMATCH"; FAIL=$((FAIL + 1)); fi
  printf "  %-28s expected %-12s got %-12s %s\n" "$1" "$2" "$actual" "$mark"
}

# reject <flags...>: an unsupported setting must print an error and exit with status 1
reject() {
  echo ""
  echo "=== reject $*"
  ERR=$(gunzip -c traces/test.trace.gz | ./cache.out "$@" 2>&1 >/dev/null)
  STATUS=$?
  check "exit status" 1 "$STATUS"
  case "$ERR" in Error:*) printed=yes ;; *) printed=no ;; esac
  check "error printed" yes "$printed"
}

# 8. Set conflict. A (0x0000) and B (0x4000) are 16 KB apart, so they share a set.
#    Direct mapped, A B A B keep evicting each other: 4 misses, 4 + 4*30 = 124 cycles.
run unit_conflict -s 16 -a 1 -l 16 -mp 30
check "execution time" 124
check "load_misses" 4
check "load_hits" 0
#    2-way holds both blocks: 2 misses, 2 hits, 4 + 2*30 = 64 cycles.
run unit_conflict -s 16 -a 2 -l 16 -mp 30
check "execution time" 64
check "load_misses" 2
check "load_hits" 2

# 9. Dirty eviction. Store A (the line becomes dirty), then load B in the same set.
#    2 misses and 1 dirty eviction: 2 + 2*30 + 2 = 64 cycles.
run unit_dirty -s 16 -a 1 -l 16 -mp 30
check "execution time" 64
check "dirty evictions" 1
check "store_misses" 1
check "load_misses" 1
#    Control: load A instead of storing it. No dirty eviction: 2 + 2*30 = 62 cycles.
run unit_clean -s 16 -a 1 -l 16 -mp 30
check "execution time" 62
check "dirty evictions" 0

# 10. Inside one block. 0x100, 0x104, 0x108 (store) and 0x10C share one 16 B block;
#     0x110 starts the next. 2 misses, 3 hits: 5 + 2*30 = 65 cycles.
run unit_block -s 16 -a 1 -l 16 -mp 30
check "execution time" 65
check "load_misses" 2
check "load_hits" 2
check "store_hits" 1

# 11. LRU order, 4-way. One set sees A B C D A E B C A.
#     LRU evicts B for E, C for B and D for C, so both later A's hit:
#     7 misses, 2 hits, 9 + 7*30 = 219 cycles. (FIFO would evict A for E and give 6 misses, 3 hits.)
run unit_lru4 -s 16 -a 4 -l 16 -mp 30
check "execution time" 219
check "load_misses" 7
check "load_hits" 2
#     LRU order, 8-way. One set sees blocks 0-7, then 0 8 1 2 0.
#     LRU evicts 1 for 8, 2 for 1 and 3 for 2: 11 misses, 2 hits,
#     13 + 11*30 = 343 cycles. (FIFO would give 10 misses, 3 hits.)
run unit_lru8 -s 16 -a 8 -l 16 -mp 30
check "execution time" 343
check "load_misses" 11
check "load_hits" 2

# 12. Input checks. Unsupported settings are rejected.
reject -s 20 -a 1 -l 16 -mp 30
reject -s 16 -a 3 -l 16 -mp 30
reject -s 16 -a 1 -l 8 -mp 30
reject -s 16 -a 1 -l 16 -mp 0
#     A no-cache run still works with the default ways and block size:
#     31 instructions + 5 loads * 30 + 2 stores * 2 = 185 cycles.
run test -s 0 -mp 30
check "execution time" 185

echo ""
echo "Unit tests: $PASS values match, $FAIL mismatched"
[ "$FAIL" -eq 0 ]
