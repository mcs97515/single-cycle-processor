// L1 data cache simulator: write-allocate, write-back, LRU replacement.
// Reads a memory trace from stdin and reports cycles, miss rates, CPI and AMAT.
//
// Trace line format: "# LS ADDRESS IC"
//   LS      0 = load, 1 = store
//   ADDRESS 32-bit byte address (hex)
//   IC      instructions executed since the previous access, including this one
//
// Timing model: every instruction takes 1 cycle; every miss stalls for
// miss_penalty cycles; evicting a dirty line adds 2 more (write buffer).

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// Cache configuration (defaults, overridden by command-line flags)
int associativity = 2;    // Ways per set (1 = direct mapped)
int blocksize_bytes = 32; // Bytes per cache line
int cachesize_kb = 64;    // Total data capacity in KB
int miss_penalty = 30;    // Stall cycles per miss

double clock_rate = 2.0; // Clock rate in GHz

#define DIRTY_EVICT_PENALTY 2 // Extra cycles to write back a dirty line
#define STORE_BUFFER_CYCLES 2 // Cycles to account for store buffer latency

// One cache line. Only bookkeeping is stored; the simulator never needs the data.
typedef struct
{
  unsigned char valid; // Line holds a block
  unsigned char dirty; // Line was written since it was filled
  unsigned long tag;   // Upper address bits identifying the block (up to 21 bits)
  unsigned long lru;   // Access number of the last use; smallest = least recently used
} cache_line;

void print_usage()
{
  printf("Usage: gunzip -c <tracefile> | ./cache.out -a <assoc> -l <blksz> -s <size> -mp <mispen>\n");
  printf("  <tracefile>: The memory trace file\n");
  printf("  -a <assoc>: The associativity of the cache\n");
  printf("  -l <blksz>: The blocksize (in bytes) of the cache\n");
  printf("  -s <size>: The size (in KB) of the cache\n");
  printf("  -mp <mispen>: The miss penalty (in cycles) of a miss\n");
  printf("  -cr <clockrate>: The clock rate (in GHz) of the processor\n");
  exit(0);
}

double size_adder(int kb, int no_cache)
{
  if (no_cache)
  {
    return 0;
  }

  switch (kb)
  {
  case 16:
    return 0;
  case 32:
    return 0.05;
  case 64:
    return 0.10;
  case 128:
    return 0.15;
  default:
    return 0;
  }
}

double assoc_adder(int ways, char no_cache)
{

  if (no_cache)
  {
    return 0;
  }

  switch (ways)
  {
  case 1:
    return 0;
  case 2:
    return 0.05;
  case 4:
    return 0.075;
  case 8:
    return 0.10;
  default:
    return 0;
  }
}

// Performs one access on the set selected by `index`.
//   cache        array of all lines; set s occupies [s * associativity, (s + 1) * associativity)
//   index, tag   set number and tag of the accessed block
//   is_store     1 for a store, 0 for a load
//   timestamp    current access number, used for LRU
//   dirty_evict  set to 1 if a dirty line was evicted to make room
// Returns 1 on a hit, 0 on a miss.
int access_cache(cache_line *cache, unsigned long index, unsigned long tag, int is_store, unsigned long timestamp, int *dirty_evict)
{
  cache_line *this_set = &cache[index * associativity];

  // Look for a hit in the target set
  for (int i = 0; i < associativity; i++)
  {
    if (this_set[i].valid && this_set[i].tag == tag)
    {
      this_set[i].lru = timestamp;
      // Stores mark the line dirty; loads leave the dirty bit alone
      if (is_store)
      {
        this_set[i].dirty = 1;
      }
      return 1;
    }
  }

  // Miss: choose a victim. Prefer the first invalid way; otherwise evict the LRU way.
  unsigned long smallest_lru = this_set[0].lru;
  int invalid_index = 0, smallest_lru_index = 0;
  char found_invalid = 0;

  for (int i = 0; i < associativity; i++)
  {
    invalid_index = i;

    // Track the least recently used way in case every way is valid
    if (this_set[i].lru < smallest_lru)
    {
      smallest_lru = this_set[i].lru;
      smallest_lru_index = i;
    }

    // An empty way needs no eviction, so take the first one found
    if (this_set[i].valid == 0)
    {
      found_invalid = 1;
      break;
    }
  }

  int victim_index = smallest_lru_index;
  if (found_invalid)
  {
    victim_index = invalid_index;
  }

  // Write-back: replacing a modified line costs a writeback. Check before overwriting.
  if (this_set[victim_index].valid && this_set[victim_index].dirty)
  {
    *dirty_evict = 1;
  }

  // Write-allocate: fill the line on loads and stores alike.
  // The new line is dirty only if this access is a store.
  this_set[victim_index].valid = 1;
  this_set[victim_index].tag = tag;
  this_set[victim_index].lru = timestamp;
  this_set[victim_index].dirty = is_store ? 1 : 0;

  return 0;
}

// Returns 1 if value is one of the n entries in allowed, 0 otherwise.
//   value    the setting to check (e.g. associativity from -a)
//   allowed  list of supported values
//   n        number of entries in allowed
int is_allowed(int value, const int *allowed, int n)
{
  for (int i = 0; i < n; i++)
  {
    if (value == allowed[i])
    {
      return 1;
    }
  }
  return 0;
}

int main(int argc, char *argv[])
{
  // Fields of one trace line
  char marker;
  int loadstore, icount;
  unsigned long address;

  // Cache geometry, computed from the flags
  long cache_bytes = 0, num_sets = 0, num_lines = 0;

  // Per-access values
  unsigned long block_addr = 0, index = 0, tag = 0;
  unsigned long access_count = 0; // Running access number, used as the LRU timestamp
  int hit = 0, dirty_evict = 0;

  // Totals over the whole trace
  long total_instructions = 0, total_loads = 0, total_stores = 0;
  long load_hits = 0, load_misses = 0, store_hits = 0, store_misses = 0;
  long dirty_evictions = 0;

  // Results, computed after the trace is read
  long total_memory_accesses = 0, total_misses = 0, stall_cycles = 0, execution_cycles = 0;
  double total_adder = 0, execution_time = 0, effective_clock_rate = 0;

  // Process the command line arguments
  int j = 1;
  while (j < argc)
  {
    if (strcmp("-a", argv[j]) == 0)
    {
      j++;
      if (j >= argc)
        print_usage();
      associativity = atoi(argv[j]);
      j++;
    }
    else if (strcmp("-l", argv[j]) == 0)
    {
      j++;
      if (j >= argc)
        print_usage();
      blocksize_bytes = atoi(argv[j]);
      j++;
    }
    else if (strcmp("-s", argv[j]) == 0)
    {
      j++;
      if (j >= argc)
        print_usage();
      cachesize_kb = atoi(argv[j]);
      j++;
    }
    else if (strcmp("-mp", argv[j]) == 0)
    {
      j++;
      if (j >= argc)
        print_usage();
      miss_penalty = atoi(argv[j]);
      j++;
    }
    else if (strcmp("-cr", argv[j]) == 0)
    {
      j++;
      if (j >= argc)
        print_usage();
      clock_rate = atof(argv[j]);
      j++;
    }
    else
    {
      print_usage();
    }
  }

  // -s 0 means no cache: every load goes to memory, every store to the write buffer
  char no_cache = (cachesize_kb == 0);

  // Reject settings outside the project's ranges. A size, way count or block size
  // that is not supported would silently give a wrong number of sets.
  // Errors go to stderr and the program exits with status 1.
  const int sizes_kb[] = {0, 16, 32, 64, 128}; // 0 = no cache
  const int ways[] = {1, 2, 4, 8};
  const int blocks[] = {16, 32, 64, 128}; // bytes
  if (!is_allowed(cachesize_kb, sizes_kb, 5))
  {
    fprintf(stderr, "Error: cache size %d KB is not supported (use 0, 16, 32, 64 or 128)\n", cachesize_kb);
    return 1;
  }
  // Associativity and block size are unused without a cache, so only check them with one
  if (!no_cache && !is_allowed(associativity, ways, 4))
  {
    fprintf(stderr, "Error: associativity %d is not supported (use 1, 2, 4 or 8)\n", associativity);
    return 1;
  }
  if (!no_cache && !is_allowed(blocksize_bytes, blocks, 4))
  {
    fprintf(stderr, "Error: block size %d bytes is not supported (use 16, 32, 64 or 128)\n", blocksize_bytes);
    return 1;
  }
  if (miss_penalty <= 0)
  {
    fprintf(stderr, "Error: miss penalty must be a positive number of cycles\n");
    return 1;
  }
  if (clock_rate <= 0)
  {
    fprintf(stderr, "Error: clock rate must be a positive number of GHz\n");
    return 1;
  }

  // Print out cache configuration (associativity and block size are unused without a cache)
  printf("Cache parameters:\n");
  if (no_cache)
  {
    printf("Cache\t\t\t\tnone\n");
  }
  else
  {
    printf("Cache Size (KB)\t\t\t%d\n", cachesize_kb);
    printf("Cache Associativity\t\t%d\n", associativity);
    printf("Cache Block Size (bytes)\t%d\n", blocksize_bytes);
  }
  printf("Miss penalty (cyc)\t\t%d\n", miss_penalty);
  printf("Clock rate (GHz)\t\t%.2f\n", clock_rate);
  printf("\n");

  // Cache shape: each set holds `associativity` lines of `blocksize_bytes` each
  cache_bytes = cachesize_kb * 1024;
  num_sets = cache_bytes / (blocksize_bytes * associativity);
  num_lines = num_sets * associativity;

  // calloc zeroes every line, so the cache starts empty (all invalid, all clean)
  cache_line *cache = NULL; // Stays NULL in no-cache mode

  if (!no_cache)
  {
    cache = calloc(num_lines, sizeof(cache_line));
    if (cache == NULL)
    {
      printf("calloc failed\n");
      return 1;
    }
  }

  // Simulate each memory access in the trace
  while (scanf("%c %d %lx %d\n", &marker, &loadstore, &address, &icount) != EOF)
  {
    total_instructions += icount;
    if (loadstore == 0)
    {
      total_loads++;
    }
    else
    {
      total_stores++;
    }

    dirty_evict = 0;
    if (!no_cache)
    {
      // Split the address: drop the byte offset, then index selects the set and tag identifies the block
      block_addr = address / blocksize_bytes;
      index = block_addr % num_sets;
      tag = block_addr / num_sets;

      access_count++;
      hit = access_cache(cache, index, tag, loadstore, access_count, &dirty_evict);
    }
    else
    {
      // No cache: every access goes to memory
      hit = 0;
    }

    // Tally the outcome
    if (hit == 1)
    {
      if (loadstore == 0)
      {
        load_hits++;
      }
      else
      {
        store_hits++;
      }
    }
    else
    {
      if (loadstore == 0)
      {
        load_misses++;
      }
      else
      {
        store_misses++;
      }
    }

    if (dirty_evict == 1)
    {
      dirty_evictions++;
    }
  }

  // Derived results: execution time = 1 cycle per instruction + stall cycles
  total_memory_accesses = total_loads + total_stores;
  total_misses = load_misses + store_misses;
  if (!no_cache)
  {
    stall_cycles = total_misses * miss_penalty + dirty_evictions * DIRTY_EVICT_PENALTY;
  }
  else
  {
    stall_cycles = total_loads * miss_penalty + total_stores * STORE_BUFFER_CYCLES;
  }

  execution_cycles = total_instructions + stall_cycles;
  total_adder = size_adder(cachesize_kb, no_cache) + assoc_adder(associativity, no_cache);
  execution_time = ((double)execution_cycles / clock_rate) * (1 + total_adder);
  effective_clock_rate = clock_rate / (1 + total_adder);

  printf("Simulation results:\n");
  printf("\texecution time %ld cycles\n", execution_cycles);
  printf("\telapsed time %.2f ns\n", execution_time);
  printf("\teffective clock rate %.2f GHz\n", effective_clock_rate);
  printf("\tinstructions %ld\n", total_instructions);
  printf("\tmemory accesses %ld\n", total_memory_accesses);
  printf("\toverall miss rate %.2f\n", (double)total_misses / total_memory_accesses);
  printf("\tread miss rate %.2f\n", (double)load_misses / total_loads);
  printf("\tmemory CPI %.2f\n", (double)stall_cycles / total_instructions);
  printf("\ttotal CPI %.2f\n", (double)execution_cycles / total_instructions);
  printf("\taverage memory access time %.2f cycles\n", (double)stall_cycles / total_memory_accesses);
  printf("\tdirty evictions %ld\n", dirty_evictions);
  printf("\tload_misses %ld\n", load_misses);
  printf("\tstore_misses %ld\n", store_misses);
  printf("\tload_hits %ld\n", load_hits);
  printf("\tstore_hits %ld\n", store_hits);

  free(cache); // free(NULL) is a no-op, so this is safe in no-cache mode too
  return 0;
}
