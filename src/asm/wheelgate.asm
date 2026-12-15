; 0xE81F9C0: weapon wheel in missions. The weapon wheel script asks, for each gun, a helper "may this gun be picked";
; script offset 0x66B65 there returns 0 (greyed out) when bit 4 of the gun's flags is set, which some mission parts
; set for every gun. The script VM branch applier 0xF960AC jumps here: when that one branch (short JZ, fall-through
; = greyed out) is in the weapon wheel script (two code signatures), it is turned into the jump, so the script goes on
; to the game's own weapon checks (0x6D7CCC0 'may use weapon' and the rest) as when the guns are free.
; Registers: rax = op + 2, rdx = jump distance (1 = fall through). rbx, r12, r14 are free (the dispatcher 0xF8EDED
; writes them before it reads them).
bits 64
org 0xE81F9C0
    cmp rdx, 1
    jne go
    mov rbx, [rbp - 0x4B8]
    mov rbx, [rbx + 0xE8]               ; script code base
    lea r12, [rbx + 0x66B65 + 2]
    cmp rax, r12
    jne go
    mov r14, 0xa620b6e2d94f4068         ; import call + JZ at 0x66B5F
    cmp [rbx + 0x66B5F], r14
    jne go
    mov r14, 0xb50be89fdbd5cd1f         ; native call at 0x66AD3
    cmp [rbx + 0x66AD3], r14
    jne go
    mov edx, 5                          ; -> 0x66B6C, as when the gun is free
    lock inc dword [rel CNT]
go:
    add r11, rdx
    lea r9, [rax + rdx + 2]
    jmp 0xF8EDED
CNT equ $$ + (0xE81F914 - 0xE81F9C0)
