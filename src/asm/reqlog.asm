; Request-object logger (diagnostic). Function 0x1ED9ED0 (update of one queued object, called from the queue walker
; 0x1ED9820) starts with push rbp / mov rbp,rsp / push r15 / push r14 (8 bytes); they are replaced by a jmp here.
; One 48-byte entry per object and window: obj, [obj+0x50], vtable low 32, id [+8], state mask (1 << [+0xEC]),
; [+0xC8], calls, [+0xC], word [+0x14C], args (sil | dl<<8 | cl<<16 | r8b<<24). The payload reads and clears it.
bits 64
default rel
org 0xE83C800
TAB  equ 0xE83C900
NMAX equ 112
USED equ 0xE83DF00
DROP equ 0xE83DF04
%define R(x) [rel rl + ((x) - 0xE83C800)]
rl:
    push rax
    push rcx
    push rdx
    push r11
    movzx r11d, r8b
    shl r11d, 8
    mov r11b, cl
    shl r11d, 8
    mov r11b, dl
    shl r11d, 8
    mov r11b, sil
    mov ecx, R(USED)
    xor eax, eax
.l: cmp eax, ecx
    jae .new
    imul edx, eax, 48
    push rax
    lea rax, R(TAB)
    add rdx, rax
    pop rax
    cmp [rdx], rdi
    je .upd
    inc eax
    jmp .l
.new:
    cmp ecx, NMAX
    jae .drop
    inc dword R(USED)
    imul edx, ecx, 48
    lea rax, R(TAB)
    add rdx, rax
    mov [rdx], rdi
    mov rax, [rdi + 0x50]
    mov [rdx + 8], rax
    mov rax, [rdi]
    mov [rdx + 16], eax
    mov eax, [rdi + 8]
    mov [rdx + 20], eax
    xor eax, eax
    mov [rdx + 24], eax
    mov [rdx + 32], eax
.upd:
    mov ecx, [rdi + 0xEC]
    and ecx, 31
    mov eax, 1
    shl eax, cl
    or [rdx + 24], eax
    mov eax, [rdi + 0xC8]
    mov [rdx + 28], eax
    inc dword [rdx + 32]
    mov eax, [rdi + 0xC]
    mov [rdx + 36], eax
    movzx eax, word [rdi + 0x14C]
    mov [rdx + 40], eax
    mov [rdx + 44], r11d
    jmp .out
.drop:
    inc dword R(DROP)
.out:
    pop r11
    pop rdx
    pop rcx
    pop rax
    push rbp
    mov rbp, rsp
    push r15
    push r14
    jmp 0x1ED9ED8
