; Native trace (diagnostic): the script VM's native call (0xF954CC: mov [rax+rcx*8-0x8F4], r13d / call r12)
; jumps here. Counts every native call by handler rva in TAB (8192 x {u32 rva, u32 count}), then calls it.
bits 64
default rel
org 0xE820000
EN    equ 0xE820200
USED  equ 0xE820204
TAB   equ 0xE821000
IMG0  equ 0x0
%define R(x) [rel cave + ((x) - 0xE820000)]
cave:
    mov [rax + rcx*8 - 0x8F4], r13d
    cmp dword R(EN), 0
    je .call
    lea r10, R(IMG0)
    mov r11, r12
    sub r11, r10
    mov r10d, r11d
    mov eax, r10d
    imul eax, eax, 0x9E3779B1
    shr eax, 19
    lea r11, R(TAB)
.probe:
    cmp dword [r11 + rax*8], r10d
    je .hit
    cmp dword [r11 + rax*8], 0
    je .empty
    inc eax
    and eax, 0x1FFF
    jmp .probe
.empty:
    cmp dword R(USED), 6000
    jae .call
    inc dword R(USED)
    mov dword [r11 + rax*8], r10d
.hit:
    inc dword [r11 + rax*8 + 4]
.call:
    call r12
    jmp 0xF954D7
