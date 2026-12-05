import argparse
import csv
import re
import sys

# Changes Fall26 (ISA F2026.5)
# Memory is compared by parsed address, not by line order. Duplicate, missing or
# extra addresses, unequal row counts, malformed input and mismatched values all
# FAIL. Exit status: 0 = PASS, 1 = the memories differ, 2 = input or usage error.

EXIT_PASS = 0
EXIT_FAIL = 1
EXIT_INPUT_ERROR = 2

DATA_START = 0x400          # instruction memory is below 0x400, data memory from 0x400 up

HEX_FIELD = re.compile(r'^0[xX][0-9a-fA-F]{1,8}$')

GREEN_PASS = '\033[92mPASS\033[0m'
RED_FAIL = '\033[91mFAIL\033[0m'


# Reads one memory dump: a header line "Address,Value", then one "0xADDRESS,0xVALUE"
# row per word. Returns ({address: value}, number of rows, list of input errors).
def ReadMemoryFile(path, name):
    memory = {}
    rows = 0
    errors = []
    try:
        # utf-8-sig drops the byte order mark some tools write at the start
        with open(path, newline='', encoding='utf-8-sig') as f:
            lines = list(csv.reader(f))
    except (OSError, UnicodeDecodeError) as e:
        return memory, rows, ['%s file %s could not be read: %s' % (name, path, e)]

    lines = [(n, [field.strip() for field in line]) for n, line in enumerate(lines, 1)
             if any(field.strip() for field in line)]
    if not lines or [field.lower() for field in lines[0][1]] != ['address', 'value']:
        return memory, rows, ['%s file %s: first line must be the header Address,Value' % (name, path)]

    for n, line in lines[1:]:
        rows += 1
        if len(line) != 2 or not HEX_FIELD.match(line[0]) or not HEX_FIELD.match(line[1]):
            errors.append('%s file line %d is malformed: %s' % (name, n, ','.join(line)))
            continue
        address = int(line[0], 16)
        if address in memory:
            errors.append('%s file line %d: duplicate address 0x%08X' % (name, n, address))
            continue
        memory[address] = int(line[1], 16)
    return memory, rows, errors


def FormatResult(address, expected, received, passed, condensed):
    status = GREEN_PASS if passed else RED_FAIL
    if condensed:
        return '[%s] [%s | %s] %s' % (address, expected, received, status)
    return '[%s] %s\nExpected:%s\nReceived:%s\n' % (address, status, expected, received)


# Compares the two memories address by address.
# source = output to test | verification = correct output (from emulator)
def CompareFiles(source, verification, args, allFlag=False):

    differences = []
    instructionError = False
    dataError = False

    for address in sorted(set(source) | set(verification)):
        wordAddress = '0x%08X' % address
        isData = address >= DATA_START

        if address not in source or address not in verification:
            missing = 'MISSING' if address not in source else 'EXTRA'
            expected = '0x%08X' % verification[address] if address in verification else '(none)'
            received = '0x%08X' % source[address] if address in source else '(none)'
            differences.append(FormatResult(wordAddress, expected, received + ' ' + missing, False, args.condensed))
            if isData:
                dataError = True
            else:
                instructionError = True
            continue

        # prints out differences for individual bytes
        if args.byte:
            for i in range(4):
                shift = 24 - 8 * i      # big-endian: byte 0 is the most significant
                sourceByte = (source[address] >> shift) & 0xFF
                verificationByte = (verification[address] >> shift) & 0xFF
                passed = sourceByte == verificationByte
                if not passed:
                    if isData:
                        dataError = True
                    else:
                        instructionError = True
                if allFlag or not passed:
                    differences.append(FormatResult('0x%08X' % (address + i), '0b{:08b}'.format(verificationByte),
                                                    '0b{:08b}'.format(sourceByte), passed, args.condensed))

        # prints out differences a word at a time
        else:
            passed = source[address] == verification[address]
            if not passed:
                if isData:
                    dataError = True
                else:
                    instructionError = True
            if allFlag or not passed:
                differences.append(FormatResult(wordAddress, '0x%08X' % verification[address],
                                                '0x%08X' % source[address], passed, args.condensed))

    instructionStatus = RED_FAIL if instructionError else GREEN_PASS
    dataStatus = RED_FAIL if dataError else GREEN_PASS
    return differences, instructionStatus, dataStatus, not (instructionError or dataError)



###################
## Program Intro ##
###################

# Setup ArgumentParser object to parse flags
parser = argparse.ArgumentParser(
                    prog='SelfChecker',
                    description='Compares two memory output files and outputs the differences. '
                                'Exit status: 0 = PASS, 1 = FAIL, 2 = input or usage error.',
                    epilog='Written by CSEE 4290 Fall 2023')

# Add optional flags to parser object
parser.add_argument('-a','--all',action='store_true',help='outputs the entire contents of memory',required=False)
parser.add_argument('-b','--byte',action='store_true',help='outputs differences at byte (8-bit) locations in memory',required=False)
parser.add_argument('-w','--word',action='store_true',help='outputs differences at word (32-bit) locations in memory (default)',required=False)
parser.add_argument('-c','--condensed',action='store_true',help='outputs differences in a condensed, column, colored format',required=False)
parser.add_argument('-e','--expanded',action='store_true',help='outputs differences in a verbose format (default)',required=False)
parser.add_argument('-f','--file',action='store',help='redirects output to specified text file',required=False)
parser.add_argument('-s','--source',action='store',help='select the memory output from the source computer to test',required=True)
parser.add_argument('-v','--verification',action='store',help='select the memory output from the known correct output for verification',required=True)

args = parser.parse_args()      # argparse itself exits with status 2 on a usage error

flagErrors = []
# adds an error if both word and byte flag are used
if (args.word and args.byte):
    flagErrors.append('error: byte and word flags are mutually exclusive')
# adds an error if both condensed and expanded flag are used
if (args.condensed and args.expanded):
    flagErrors.append('error: condensed and expanded flags are mutually exclusive')

# prints usage errors if any found and exits the program
if (flagErrors):
    parser.print_usage()
    for line in flagErrors:
        print(line)
    sys.exit(EXIT_INPUT_ERROR)

# read files: source = output to test | verification = correct output (from emulator)
source, sourceRows, sourceErrors = ReadMemoryFile(args.source, 'Source')
verification, verificationRows, verificationErrors = ReadMemoryFile(args.verification, 'Verification')

# Malformed input can't be compared reliably, so it fails before any comparison
inputErrors = sourceErrors + verificationErrors
if (inputErrors):
    for error in inputErrors[:50]:
        print(error)
    if (len(inputErrors) > 50):
        print('... and %d more input errors' % (len(inputErrors) - 50))
    print('Result: %s (input error)' % RED_FAIL)
    sys.exit(EXIT_INPUT_ERROR)

differences, instructionStatus, dataStatus, memoryMatches = CompareFiles(source,verification,args,args.all)

passed = memoryMatches and sourceRows == verificationRows

# Outputs to terminal by default
# Otherwise outputs to file specified by file flag
print('Instruction Memory: %s'%instructionStatus)
print('Data Memory: %s'%dataStatus)
if (sourceRows != verificationRows):
    print('Row count: %s (source has %d rows, verification has %d)' % (RED_FAIL, sourceRows, verificationRows))
if (differences):
    # prints errors in differences list to standard outupt
    if (args.file is None):
        print('\nMemory Output\n')
        if (args.condensed):
            print(' Address      Expected     Received')
        for error in differences:
            print(error)
    # prints errors in differences list to specified file
    else:
        outputFile = open(args.file, 'w')
        outputFile.write('Memory Output\n\n')
        if (args.condensed):
            outputFile.write(' Address      Expected     Received\n')
        for error in differences:
            outputFile.write('%s\n'%error)
        outputFile.close()
print('Result: %s' % (GREEN_PASS if passed else RED_FAIL))

sys.exit(EXIT_PASS if passed else EXIT_FAIL)
