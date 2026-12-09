; Flag-word capture (diagnostic): the VM's "push dword field of local 0" handler (0xF9045E) jumps here. When the main
; script's bit-test helper at 0x1097DC reads its flag word (instruction 0x1097E3, operand 0x1097E5), the struct pointer
; (local 0) is saved to FLAGPTR; the flag word is the dword at FLAGPTR + 8. Per (caller return ip, struct) the
; table FTAB (256 x 32 B: ret, ptr, OR of word, OR of ~word, count) collects what was seen; emptied every 0.5 s.
bits 64
default rel
org 0xE820A00
MAINPROG equ 0xE820210
FLAGPTR  equ 0xE820268
FLAGCNT  equ 0xE820270
FU       equ 0xE820274
FTAB     equ 0xE83E000
%define R(x) [rel fc + ((x) - 0xE820A00)]
fc:
    mov rsi, [rbp - 0x498]
    movzx edx, dl
    mov r9, r11
    push rax
    push r8
    push r10
    mov r8, [rbp - 0x4B8]
    cmp r8, R(MAINPROG)
    jne .x
    mov r10, r11
    sub r10, [r8 + 0xE8]
    cmp r10d, 0x1097E5
    jne .x
    push rcx
    push rdx
    push r9
    mov rax, [rsi + 0x48]
    mov r9, [rax - 0x38]         ; caller's return ip
    mov rax, [rax + 0x10]
    mov rax, [rax]               ; struct pointer
    mov R(FLAGPTR), rax
    inc dword R(FLAGCNT)
    mov edx, [rax + 8]           ; flag word
    mov r10, r9
    xor r10, rax
    mov rcx, r10
    shr rcx, 4
    xor r10, rcx
    imul r10d, r10d, 0x9E3779B1
    shr r10d, 24                 ; 256 slots
    lea r8, R(FTAB)
.p:
    mov ecx, r10d
    shl ecx, 5
    cmp qword [r8 + rcx], r9
    jne .ne
    cmp qword [r8 + rcx + 8], rax
    je .h
.ne:
    cmp qword [r8 + rcx], 0
    je .e
    inc r10d
    and r10d, 0xFF
    jmp .p
.e:
    cmp dword R(FU), 240
    jae .y
    inc dword R(FU)
    mov qword [r8 + rcx], r9
    mov qword [r8 + rcx + 8], rax
.h:
    or dword [r8 + rcx + 16], edx          ; OR of the flag word seen this window
    not edx
    or dword [r8 + rcx + 20], edx          ; OR of its inverse (bits seen clear)
    inc dword [r8 + rcx + 24]
.y:
    pop r9
    pop rdx
    pop rcx
.x:
    pop r10
    pop r8
    pop rax
    jmp 0xF9046B
