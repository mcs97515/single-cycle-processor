

Working Repository for Memory Module


## Memory Module

The Memory module is implemented in a file called `Instruction_and_data.v`. This file reads the memory from a file named `output.mem` and loads it into an internal array.
Instruction and Data Memory is combined into one singular verilog module for simplicities sake.
The module asumes the bus width is 8-bits, but it uses 32-bit memory addresses.

## Running the Assembler

To run the assembler you need to run the following command.

Note: This will create the `output.mem` in the folder you ran the command from.

```
python ./parser/assembler.py ./tests/<Assembly File> ./parser/instructions.json
