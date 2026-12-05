    MOV r0, data1           ; load address of data1 into r0
    LOAD r1, r0             ; load the value at data1 into r1
    ADD r1, r1, #0x-2       ; add -2 to the value in r1
    STOR r1, r0             ; store the value of r1 into data1 (pointed to by r0)

    MOV r0, data2           ; load address of data2 into r0
    LOAD r1, r0             ; load the value at data2 into r1
    ADD r1, r1, #0x2        ; add 2 to the value in r1
    STOR r1, r0             ; store the value of r1 into data2 (pointed to by r0)

    HALT                    ; exit the program
                            ; program should result in:
                            ; data1 = 0xABCB
                            ; data2 = 0x1236

    ORG #0x100              ; set following data to start at address 0x100
data1:                      ; label address for data1
    FCB #0xABCD             ; store 0xABCD in data1
data2:                      ; label address for data2
    FCB #0x1234             ; store 0x1234 in data2
