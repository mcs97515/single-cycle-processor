# Kadane's Maximum Subarray Algorithim

## Description
- Given an array of integers, find the largest possible sum of any contiguous subarray.
- Visual intuation of this program and current Data Set:
```
    Start:   [1]
    Extend:  [1,2]  sum=3
    Extend:  [1,2,3]  sum=6
    Extend:  [1,2,3,4]  sum=10
    Extend:  [1,2,3,4,5]  sum=15
    Extend:  [1,2,3,4,5,6]  sum=21
    Extend:  [1,2,3,4,5,6,7]  sum=28
    Extend:  [1,2,3,4,5,6,7,8]  sum=36
    Extend:  [1,2,3,4,5,6,7,8,9]  sum=45
    Extend:  [1,2,3,4,5,6,7,8,9,10]  sum=55 -> 0x00000037
```


## Setup

- Navigate to src/assembler in Git Bash terminal
    - Run this command assuming Kadane_max_alg_test.asm is under assembler/tests: (`python3 parser/assembler.py tests/Kadane_max_alg_test.asm parser/instructions.json`)
- Navigate to powershell under directory src and run the following commands: (`iverilog -o test .\testbenches\Kadane_testbench.v`), (`vvp .\test`), (`gtkwave dump.vcd`)

## Running the Test

- R2 will store the final result of Kadane's algorithim. The final result given the data set in the top of the program should be a hex value of 0x00000037
-A testbench is provided as well that will check for passes/fails
