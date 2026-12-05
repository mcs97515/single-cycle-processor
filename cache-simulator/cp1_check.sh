#!/bin/sh
# Checkpoint 1: run the five examples from the project doc and compare every
# reported value against the doc's expected results. Run with `make cp1`.

PASS=0
FAIL=0

# run <trace> <flags...>: simulate and keep the output for the checks below
run() {
  trace=$1; shift
  echo ""
  echo "=== $trace $*"
  OUTPUT=$(gunzip -c traces/$trace.trace.gz | ./cache.out "$@")
}

# value <name>: the number printed after <name> in the results, e.g. "total CPI"
value() {
  echo "$OUTPUT" | awk -v key="$1" '
    { sub(/^\t/, "") }
    index($0, key " ") == 1 { rest = substr($0, length(key) + 2); split(rest, f, " "); print f[1]; exit }'
}

# check <name> <expected> [<actual>]: compare one value and print a row.
# An expected value of "-" means the doc's table has no such column, so skip it.
check() {
  [ "$2" = "-" ] && return
  actual=${3:-$(value "$1")}
  if [ "$actual" = "$2" ]; then mark="ok"; PASS=$((PASS + 1)); else mark="MISMATCH"; FAIL=$((FAIL + 1)); fi
  printf "  %-28s expected %-12s got %-12s %s\n" "$1" "$2" "$actual" "$mark"
}

# check_all: the full results row from the doc's tables, in the doc's order
check_all() {
  check "execution time" "$1"
  check "instructions" "$2"
  check "memory accesses" "$3"
  check "overall miss rate" "$4"
  check "read miss rate" "$5"
  check "memory CPI" "$6"
  check "total CPI" "$7"
  check "average memory access time" "$8"
  check "dirty evictions" "$9"
  shift 9
  check "load_misses" "$1"
  check "store_misses" "$2"
  check "load_hits" "$3"
  check "store_hits" "$4"
}

# 1. Sample trace, base cache (doc gives only cycles, misses and hits)
run test -s 16 -a 1 -l 16 -mp 30
check "execution time" 151
check "misses" 4 $(( $(value load_misses) + $(value store_misses) ))
check "hits" 3 $(( $(value load_hits) + $(value store_hits) ))

# 2. Sample trace, 32 KB 4-way 32 B blocks
run test -s 32 -a 4 -l 32 -mp 30
check_all 151 31 7 0.57 0.60 - 4.87 17.14 0 3 1 2 1

# 3. art, 16 KB direct mapped 16 B blocks
run art -a 1 -s 16 -l 16 -mp 30
check_all 21857966 5136716 1957764 0.28 0.30 3.26 4.26 8.54 60540 523277 30062 1208606 195819

# 4. art, 32 KB 4-way 32 B blocks
run art -s 32 -a 4 -l 32 -mp 30
check_all 20127356 5136716 1957764 0.25 0.27 - 3.92 7.66 60015 475672 20015 1256211 205866

# 5. mcf, 64 KB 8-way 32 B blocks, miss penalty 42
run mcf -a 8 -s 64 -l 32 -mp 42
check_all 143963250 19999998 6943857 0.42 0.36 6.20 7.20 17.85 995694 2036666 867426 3552806 486959

echo ""
echo "CP1 check: $PASS values match, $FAIL mismatched"
[ "$FAIL" -eq 0 ]
