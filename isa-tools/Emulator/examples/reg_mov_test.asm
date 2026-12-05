    ORG     #0x400;
    FCB     #0x0;   ; placeholder data word, result gets stored here
    ORG     #0x0;
setup:
    MOV     R1, #0x2A;   ; R1 = 0x2A (42)
    MOV     R2, R1;      ; NEW: register-form MOV, R2 = R1 (should copy 0x2A)
    ADD     R3, R2, #0x1;   ; R3 = R2 + 1 (expect 0x2B if MOV worked, 0x1 if it silently no-op'd)
    MOV     R4, #0x400;  ; R4 = pointer to the data word
    STOR    R3, R4;      ; store R3 (expect 0x2B) to memory[0x400]
    HALT;
