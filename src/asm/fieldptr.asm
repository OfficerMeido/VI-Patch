; Field-pointer capture (diagnostic): the VM's "push byte field" handler (0xF950C4) jumps here. When the main script
; runs its request-flag read (instruction at 0x76F65D, operand at 0x76F65F) the struct pointer is saved to STRUCTPTR.
bits 64
default rel
org 0xE820800
MAINPROG  equ 0xE820210
STRUCTPTR equ 0xE820230
%define R(x) [rel fp + ((x) - 0xE820800)]
fp:
    mov rax, [rbp - 0x490]
    movzx edx, dl
    mov r9, r11
    push r8
    push r10
    mov r8, [rbp - 0x4B8]
    cmp r8, R(MAINPROG)
    jne .x
    mov r10, r11
    sub r10, [r8 + 0xE8]
    cmp r10d, 0x76F65F
    jne .x
    mov r8, [rax]
    mov r8, [r8 - 8]
    mov R(STRUCTPTR), r8
.x:
    pop r10
    pop r8
    jmp 0xF950D1
