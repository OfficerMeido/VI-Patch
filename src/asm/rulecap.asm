; Rule-check capture (diagnostic): the area-rule evaluators 0x1EBE520 (0), 0x1EC1100 (1) and 0x20D28A0 (2) are wrapped:
; their first 6 bytes jump to a stub here that calls the real function, then counts the result per (function, caller)
; in TAB (512 x {u32 key = fn << 28 | caller rva, u32 false, u32 true, u32 0}) and returns to the caller.
; FORCE != 0: function 0 answers yes (after its real answer is counted).
bits 64
default rel
org 0xE811A00
TAB   equ 0xE81A000
USED  equ 0xE811F00
FORCE equ 0xE811F04
IMG0  equ 0x0
%define R(x) [rel s0 + ((x) - 0xE811A00)]
s0: sub rsp, 8
    call b0
    add rsp, 8
    mov r11, [rsp]
    xor r10d, r10d
    jmp rec
s1: sub rsp, 8
    call b1
    add rsp, 8
    mov r11, [rsp]
    mov r10d, 1
    jmp rec
s2: sub rsp, 8
    call b2
    add rsp, 8
    mov r11, [rsp]
    mov r10d, 2
    jmp rec
b0: push rbp
    mov rbp, rsp
    push r15
    jmp 0x1EBE526
b1: push rbp
    mov rbp, rsp
    push r15
    jmp 0x1EC1106
b2: push rbp
    mov rbp, rsp
    push r15
    jmp 0x20D28A6
s3: sub rsp, 8
    call b3
    add rsp, 8
    mov r11, [rsp]
    mov r10d, 3
    jmp rec
b3: push rbp
    mov rbp, rsp
    push r15
    jmp 0x1EC25B6
s4: sub rsp, 8
    call b4
    add rsp, 8
    mov r11, [rsp]
    mov r10d, 4
    jmp rec
b4: push rbp
    mov rbp, rsp
    push r15
    jmp 0x1EC6CC6
s5: sub rsp, 8
    call b5
    add rsp, 8
    mov r11, [rsp]
    mov r10d, 5
    jmp rec
b5: push rbp
    mov rbp, rsp
    push r15
    jmp 0x1825366
rec:
    push rcx
    push rdx
    lea rcx, R(IMG0)
    sub r11, rcx
    mov ecx, r10d
    shl ecx, 28
    xor r11d, ecx
    imul ecx, r11d, 0x9E3779B1
    shr ecx, 23
    lea rdx, R(TAB)
.p: mov r10, rcx
    shl r10, 4
    add r10, rdx
    cmp [r10], r11d
    je .hit
    cmp dword [r10], 0
    je .new
    inc ecx
    and ecx, 511
    jmp .p
.new:
    cmp dword R(USED), 400
    jae .out
    inc dword R(USED)
    mov [r10], r11d
.hit:
    mov ecx, r11d
    shr ecx, 28
    cmp ecx, 2
    je .ptr
    test al, al
    jmp .cnt
.ptr:
    test rax, rax
.cnt:
    setnz cl
    movzx ecx, cl
    inc dword [r10 + 4 + rcx * 4]
.out:
    mov ecx, r11d
    shr ecx, 28
    test ecx, ecx
    jnz .r
    cmp dword R(FORCE), 0
    je .r
    mov al, 1
.r: pop rdx
    pop rcx
    ret
