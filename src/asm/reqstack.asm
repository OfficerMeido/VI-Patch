; Pick-request constructor capture (diagnostic). 0x56C3D30 builds the request object (vtable 0xA121B60) that a
; weapon pick makes outside the house. Its first 8 bytes (push rbp / mov rbp,rsp / push r15 / push r14) jump here.
; Each call: 128-byte record in a ring of 16: seq, rdi, rsi, rdx, return address, 11 return addresses of the rbp chain.
bits 64
default rel
org 0xE810000
CNT  equ 0xE810300
RING equ 0xE810400
%define R(x) [rel rs + ((x) - 0xE810000)]
rs:
    push rax
    push rcx
    push rdx
    push r11
    lock inc dword R(CNT)
    mov eax, R(CNT)
    mov ecx, eax
    and ecx, 15
    shl ecx, 7
    lea r11, R(RING)
    add r11, rcx
    mov [r11], rax
    mov [r11 + 8], rdi
    mov [r11 + 16], rsi
    mov rax, [rsp + 8]          ; saved rdx
    mov [r11 + 24], rax
    mov rax, [rsp + 32]         ; return address of the call
    mov [r11 + 32], rax
    mov rdx, rbp                ; caller's frame
    xor ecx, ecx
.w: cmp rdx, rsp
    jbe .z
    mov rax, rsp
    add rax, 0x200000
    cmp rdx, rax
    jae .z
    test dl, 7
    jnz .z
    mov rax, [rdx + 8]
    mov [r11 + 40 + rcx * 8], rax
    mov rax, [rdx]
    cmp rax, rdx
    jbe .z
    mov rdx, rax
    inc ecx
    cmp ecx, 11
    jb .w
    jmp .o
.z: mov qword [r11 + 40 + rcx * 8], 0
    inc ecx
    cmp ecx, 11
    jb .z
.o: pop r11
    pop rdx
    pop rcx
    pop rax
.t:
    inc byte [r9 + 0x370]
    jmp 0x7BBC8BD
