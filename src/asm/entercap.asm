; Function-entry capture (diagnostic): the VM's ENTER handler (0xF902FE) jumps here. When the main script enters the
; function that raises the equip-request flag (ENTER at 0x614E4, operand at 0x614E6), the caller's frame record
; (thread+0x48 frame - 0x38: return ip etc.) is saved to FRET.., and FCNT counts the entries.
bits 64
default rel
org 0xE820900
MAINPROG equ 0xE820210
FRET     equ 0xE820240
FCNT     equ 0xE820260
%define R(x) [rel ec + ((x) - 0xE820900)]
ec:
    mov r13, [rbp - 0x498]
    movzx ecx, dl
    mov edx, 1
    push rax
    push r8
    push r10
    mov r8, [rbp - 0x4B8]
    cmp r8, R(MAINPROG)
    jne .x
    mov r10, r11
    sub r10, [r8 + 0xE8]
    cmp r10d, 0x614E6
    jne .x
    mov rax, [r13 + 0x48]
    mov r10, [rax - 0x38]
    mov R(FRET), r10
    mov r10, [rax - 0x30]
    mov R(FRET + 8), r10
    mov r10, [rax - 0x28]
    mov R(FRET + 16), r10
    mov R(FRET + 24), r13
    inc dword R(FCNT)
.x:
    pop r10
    pop r8
    pop rax
    jmp 0xF9030D
