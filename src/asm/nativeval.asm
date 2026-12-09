; Native value trace (diagnostic): the script VM's native call (0xF954CC: mov [rax+rcx*8-0x8F4], r13d / call r12)
; jumps here. Counts every call by handler rva in TAB (8192 x {u32 rva, u32 count}) like nativetrace.asm, and after
; the call, for handlers in the whitelist WL (call-site record version: {u32 rva, u32 script offset, u64 program,
; u32 last result, u32 pad, u32 count}) (1024 x u32 rvas, hashed), records {u32 rva, u32 result, u32 a0, u32 a1,
; u32 a2, u32 a3, u32 count} keyed on (rva, result, a0) in SIG (1024 x 32 B, emptied by the payload every 0.5 s). ctx = rbp-0x478 (+0 args, +8 result).
bits 64
default rel
org 0xE820000
EN    equ 0xE820200
USED  equ 0xE820204
SU    equ 0xE820208
TAB   equ 0xE821000
SIG   equ 0xE832000
WL    equ 0xE831000
IMG0  equ 0x0
%define R(x) [rel cave + ((x) - 0xE820000)]
cave:
    mov [rax + rcx*8 - 0x8F4], r13d
    cmp dword R(EN), 0
    je .plain
    jmp .args                    ; per-native counting off (its table is used by the branch trace)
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
    jae .args
    inc dword R(USED)
    mov dword [r11 + rax*8], r10d
.hit:
    inc dword [r11 + rax*8 + 4]
.args:
    mov r10, [rdi]
    xor r11d, r11d
    xor eax, eax
    test r10, r10
    jz .a
    mov eax, [r10 + 8]
    shl rax, 32
    mov r11d, [r10]
    or rax, r11
    mov r11d, [r10 + 24]
    shl r11, 32
    mov ecx, [r10 + 16]
    or r11, rcx
.a:
    push rax
    push r11
    call r12
    pop r9                       ; a2 | a3 << 32
    pop r8                       ; a0 | a1 << 32
    lea r10, R(IMG0)
    mov rsi, r12
    sub rsi, r10                 ; esi = handler rva
    mov eax, esi                 ; whitelisted handler?
    imul eax, eax, 0x9E3779B1
    shr eax, 22
    lea r10, R(WL)
.w:
    cmp dword [r10 + rax*4], esi
    je .wl
    cmp dword [r10 + rax*4], 0
    je .out
    inc eax
    and eax, 0x3FF
    jmp .w
.wl:
    mov edx, r13d                ; script code offset of this native call (VM: r13 = ip - program[+0xE8])
    mov r8, [rbp - 0x4B8]        ; script program object
    mov eax, esi
    imul eax, eax, 0x9E3779B1
    mov ecx, edx
    imul ecx, ecx, 0x85EBCA77
    xor eax, ecx
    shr eax, 22
    lea r10, R(SIG)
.p:
    mov ecx, eax
    shl ecx, 5
    cmp dword [r10 + rcx], esi
    jne .ne
    cmp dword [r10 + rcx + 4], edx
    jne .ne
    cmp qword [r10 + rcx + 8], r8
    je .h
.ne:
    cmp dword [r10 + rcx], 0
    je .e
    inc eax
    and eax, 0x3FF
    jmp .p
.e:
    cmp dword R(SU), 900
    jae .out
    inc dword R(SU)
    mov dword [r10 + rcx], esi
    mov dword [r10 + rcx + 4], edx
    mov qword [r10 + rcx + 8], r8
.h:
    mov r11, [rbp - 0x478 + 8]   ; first result dword
    xor edx, edx
    test r11, r11
    jz .r
    mov edx, [r11]
.r:
    mov dword [r10 + rcx + 16], edx
    inc dword [r10 + rcx + 24]
.out:
    jmp 0xF954D7
.plain:
    call r12
    jmp 0xF954D7
