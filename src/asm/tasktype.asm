; Task-type histogram (diagnostic): the task base constructor 0x344BFE0 (edx = task type) starts with push rbp /
; mov rbp,rsp / push r15 / push r14 (8 bytes) -> jump here; counts each type < 0x800 in TT (u32 per type).
bits 64
default rel
org 0xE81E400
TT equ 0xE80C000
%define R(x) [rel tt + ((x) - 0xE81E400)]
tt: cmp edx, 0x7ff
    ja .o
    push rax
    lea rax, R(TT)
    lock inc dword [rax + rdx * 4]
    pop rax
.o: push rbp
    mov rbp, rsp
    push r15
    push r14
    jmp 0x344BFE8
