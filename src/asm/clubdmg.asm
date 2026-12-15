; 0xE81F980: no-weapon-area hit check in the hit validator 0x3CC0270. 0x1633D80(victim, position, 2) answers
; "the victim is in an area where guns do no damage" (strip club, house area); the hit was then marked no damage.
; Here the answer is ignored for every victim except the player, so NPCs there can be hurt and killed.
bits 64
org 0xE81F980
    test al, al
    je pass
    mov rax, [rbp-0x1d8]
    cmp rax, [rel PED]
    je 0x3CC0570
    lock inc dword [rel CNT]
pass:
    jmp 0x3CC11F3
PED equ $$ + (0xDCDBCB0 - 0xE81F980)
CNT equ $$ + (0xE81F910 - 0xE81F980)
