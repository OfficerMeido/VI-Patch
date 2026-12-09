; Weapon trace v2 (diagnostic). Same hook as v1 (lock 0x1050, instruction 0x1069 -> jmp here).
; 1) counts every script-mutex lock by return rva (TAB, as v1)
; 2) for return rvas in the whitelist WL (natives whose handler keeps its context in rbx, checked statically),
;    records distinct argument tuples (argc <= 4 slots) with a count in SIG. The payload empties SIG every 2 s.
bits 64
default rel
org 0xE820000
MUTEX equ 0xE6B6F10
EN    equ 0xE820200
USED  equ 0xE820204
SUSED equ 0xE820208
TAB   equ 0xE821000          ; 8192 x {u32 rva, u32 count}
WL    equ 0xE831000          ; 1024 x u32 rva (0 = empty)
SIG   equ 0xE832000          ; 512 x 64 B {u32 rva, u32 argc, u64 a[4], u32 count, pad}
IMG0  equ 0x0
%define R(x) [rel cave + ((x) - 0xE820000)]
cave:
    lea r11, R(MUTEX)
    cmp rdi, r11
    jne .done
    cmp dword R(EN), 0
    je .done
    mov rax, [rbp + 8]
    lea r10, R(IMG0)
    sub rax, r10
    mov r10d, eax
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
    jae .done
    inc dword R(USED)
    mov dword [r11 + rax*8], r10d
.hit:
    inc dword [r11 + rax*8 + 4]
    ; whitelist?
    mov eax, r10d
    imul eax, eax, 0x9E3779B1
    shr eax, 22
    lea r11, R(WL)
.wp:
    cmp dword [r11 + rax*4], r10d
    je .cap
    cmp dword [r11 + rax*4], 0
    je .done
    inc eax
    and eax, 0x3FF
    jmp .wp
.cap:
    push rcx
    push rdx
    push rsi
    mov ecx, [rbx + 0x10]
    cmp ecx, 4
    ja .out
    mov rsi, [rbx]
    test rsi, rsi
    jz .out
    sub rsp, 32
    xor eax, eax
    mov [rsp], rax
    mov [rsp + 8], rax
    mov [rsp + 16], rax
    mov [rsp + 24], rax
    xor edx, edx
.cp:
    cmp edx, ecx
    jae .cpd
    mov rax, [rsi + rdx*8]
    mov [rsp + rdx*8], rax
    inc edx
    jmp .cp
.cpd:
    mov eax, r10d
    xor eax, ecx
    imul eax, eax, 0x9E3779B1
    xor edx, edx
.hs:
    cmp edx, 4
    jae .hd
    xor eax, [rsp + rdx*8]
    xor eax, [rsp + rdx*8 + 4]
    imul eax, eax, 0x85EBCA6B
    inc edx
    jmp .hs
.hd:
    shr eax, 23
    lea r11, R(SIG)
.sp:
    mov edx, eax
    shl rdx, 6
    cmp dword [r11 + rdx], 0
    je .new
    cmp dword [r11 + rdx], r10d
    jne .nx
    cmp dword [r11 + rdx + 4], ecx
    jne .nx
    mov rsi, [rsp]
    cmp [r11 + rdx + 8], rsi
    jne .nx
    mov rsi, [rsp + 8]
    cmp [r11 + rdx + 16], rsi
    jne .nx
    mov rsi, [rsp + 16]
    cmp [r11 + rdx + 24], rsi
    jne .nx
    mov rsi, [rsp + 24]
    cmp [r11 + rdx + 32], rsi
    jne .nx
    jmp .inc
.nx:
    inc eax
    and eax, 511
    jmp .sp
.new:
    cmp dword R(SUSED), 480
    jae .free
    inc dword R(SUSED)
    mov [r11 + rdx + 4], ecx
    mov rsi, [rsp]
    mov [r11 + rdx + 8], rsi
    mov rsi, [rsp + 8]
    mov [r11 + rdx + 16], rsi
    mov rsi, [rsp + 16]
    mov [r11 + rdx + 24], rsi
    mov rsi, [rsp + 24]
    mov [r11 + rdx + 32], rsi
    mov [r11 + rdx], r10d
.inc:
    inc dword [r11 + rdx + 40]
.free:
    add rsp, 32
.out:
    pop rsi
    pop rdx
    pop rcx
.done:
    mov rax, [fs:0]
    jmp 0x1072
