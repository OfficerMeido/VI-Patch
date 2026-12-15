; 0xE81F940: health-level cap in 0x368F9D0. rbx = ped that was hit, r15d = injury level the hit would reach,
; r14d = level the game allows. For every ped except the player the cap is skipped, so the full damage stays.
bits 64
org 0xE81F940
    cmp rbx, [rel PED]
    jne nocap
    cmp r14d, r15d
    je 0x368FCF1
    jmp 0x368FB90
nocap:
    lock inc dword [rel CNT]
    jmp 0x368FCF1
PED equ $$ + (0xDCDBCB0 - 0xE81F940)
CNT equ $$ + (0xE81F90C - 0xE81F940)
