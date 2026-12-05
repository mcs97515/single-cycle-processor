# Floating Point Adder

## Overview
    This file adds two given IEEE-754 floating point numbers together and stores them back as an IEEE-754 floating point number using only integer math supported by the class ISA.

    To make sure every possible condition is checked the program is set up to loop 6 times with 6 different sets of numbers though this value can be edited and the numbers in memeory can be changed.

    The testbench verifies if the correct result is achieved by comparing the memory output to that of the emulator's output, which is provided.

## Opperations checked
    Conditional Branch: EQ, NE, LO, MI, PL, VS, VC, HI, LS, GE, LE
    Data Immediate: MOV, MOVT, ADD, SUB, SUBS, LSL, LSR
    Data Register: MULS, ADDS, AND, ANDS, OR, NOT
    Branch: B, B.cond

## How to run
    Just run with the output files and testbench as provided alongside the emulator output. You can use the assembler with the provided assembly code to get the output files as well if you so wish.

    If you wanted to run this program for fun outside of just testing then you can change the values at the top of the code to different floating point numbers as well, or change the number of loops.