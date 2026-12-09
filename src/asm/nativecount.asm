; All-native counter (diagnostic): the first instruction of the native-trace cave (0xE820000) jumps here.
; Counts each native call by handler rva in NTAB (4096 x {u32 rva, u32 count}), then goes on into that cave.
bits 64
default rel
org 0xE811400
NTAB equ 0xE812000
NUSED equ 0xE811800
IMG0 equ 0x0
%define R(x) [rel nc + ((x) - 0xE811400)]
nc:
    push rax
    push rdx
    lea rax, R(IMG0)
    mov r10, r12
    sub r10, rax
    imul r11d, r10d, 0x9E3779B1
    shr r11d, 20
    lea rax, R(NTAB)
.p: mov edx, [rax + r11 * 8]
    cmp edx, r10d
    je .hit
    test edx, edx
    je .new
    inc r11d
    and r11d, 4095
    jmp .p
.new:
    cmp dword R(NUSED), 3000
    jae .out
    inc dword R(NUSED)
    mov [rax + r11 * 8], r10d
.hit:
    inc dword [rax + r11 * 8 + 4]
.out:
    pop rdx
    pop rax
    mov [rax + rcx*8 - 0x8F4], r13d
    jmp 0xE820008
