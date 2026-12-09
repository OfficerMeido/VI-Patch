; Branch trace (diagnostic): the script VM's three conditional-branch tails jump here. For the main script
; (program object == MAINPROG) each branch counts {u32 (operand offset << 1 | taken), u32 count} in BTAB
; (8192 x 8 B, emptied by the payload every 0.5 s). Taken = jump offset not 4/1 (the fall-through lengths of the long and short forms).
bits 64
default rel
org 0xE820400
MAINPROG equ 0xE820210
MAINPROG2 equ 0xE820220
SU2      equ 0xE820228
SWTAB    equ 0xE83A000
BEN      equ 0xE820218
BU       equ 0xE82021C
BTAB     equ 0xE821000
%define R(x) [rel br_a + ((x) - 0xE820400)]

; ---- branch tail a (orig: add rdx,r11 / lea r9,[rax+rdx+2] / jmp 0xF8EDED)
br_a:
    push r8
    push r10
    push rax
    push rcx
    push rdx
    mov r10, rdx
    mov r8, rax
    mov rax, [rbp - 0x4B8]
    cmp dword R(BEN), 0
    je .s
    xor edx, edx
    cmp rax, R(MAINPROG)
    je .pg
    mov edx, 0x80000000
    cmp rax, R(MAINPROG2)
    jne .s
.pg:
    sub r8, [rax + 0xE8]
    push rdx
    xor ecx, ecx                 ; taken = jump offset is not a fall-through length (4 = long form, 1 = short form)
    cmp r10, 4
    je .nt
    cmp r10, 1
    je .nt
    mov ecx, 1
.nt:
    pop rdx
    lea ecx, [r8d*2 + ecx]
    or edx, ecx
    mov eax, edx
    imul eax, eax, 0x9E3779B1
    shr eax, 19
    lea r10, R(BTAB)
.p:
    cmp dword [r10 + rax*8], edx
    je .h
    cmp dword [r10 + rax*8], 0
    je .e
    inc eax
    and eax, 0x1FFF
    jmp .p
.e:
    cmp dword R(BU), 7000
    jae .s
    inc dword R(BU)
    mov dword [r10 + rax*8], edx
.h:
    inc dword [r10 + rax*8 + 4]
.s:
    pop rdx
    pop rcx
    pop rax
    pop r10
    pop r8
    add r11, rdx
    lea r9, [rax + rdx + 2]
    jmp 0xF8EDED

times 0x100-($-$$) db 0xCC

; ---- branch tail b (orig: add rcx,r11 / lea r9,[rdx+rcx+2] / jmp 0xF8EDED)
br_b:
    push r8
    push r10
    push rax
    push rcx
    push rdx
    mov r10, rcx
    mov r8, rdx
    mov rax, [rbp - 0x4B8]
    cmp dword R(BEN), 0
    je .s
    xor edx, edx
    cmp rax, R(MAINPROG)
    je .pg
    mov edx, 0x80000000
    cmp rax, R(MAINPROG2)
    jne .s
.pg:
    sub r8, [rax + 0xE8]
    push rdx
    xor ecx, ecx                 ; taken = jump offset is not a fall-through length (4 = long form, 1 = short form)
    cmp r10, 4
    je .nt
    cmp r10, 1
    je .nt
    mov ecx, 1
.nt:
    pop rdx
    lea ecx, [r8d*2 + ecx]
    or edx, ecx
    mov eax, edx
    imul eax, eax, 0x9E3779B1
    shr eax, 19
    lea r10, R(BTAB)
.p:
    cmp dword [r10 + rax*8], edx
    je .h
    cmp dword [r10 + rax*8], 0
    je .e
    inc eax
    and eax, 0x1FFF
    jmp .p
.e:
    cmp dword R(BU), 7000
    jae .s
    inc dword R(BU)
    mov dword [r10 + rax*8], edx
.h:
    inc dword [r10 + rax*8 + 4]
.s:
    pop rdx
    pop rcx
    pop rax
    pop r10
    pop r8
    add r11, rcx
    lea r9, [rdx + rcx + 2]
    jmp 0xF8EDED

times 0x200-($-$$) db 0xCC

; ---- branch tail c (orig: add rcx,r11 / lea r9,[rax+rcx+2] / jmp 0xF8EDED)
br_c:
    push r8
    push r10
    push rax
    push rcx
    push rdx
    mov r10, rcx
    mov r8, rax
    mov rax, [rbp - 0x4B8]
    cmp dword R(BEN), 0
    je .s
    xor edx, edx
    cmp rax, R(MAINPROG)
    je .pg
    mov edx, 0x80000000
    cmp rax, R(MAINPROG2)
    jne .s
.pg:
    sub r8, [rax + 0xE8]
    push rdx
    xor ecx, ecx                 ; taken = jump offset is not a fall-through length (4 = long form, 1 = short form)
    cmp r10, 4
    je .nt
    cmp r10, 1
    je .nt
    mov ecx, 1
.nt:
    pop rdx
    lea ecx, [r8d*2 + ecx]
    or edx, ecx
    mov eax, edx
    imul eax, eax, 0x9E3779B1
    shr eax, 19
    lea r10, R(BTAB)
.p:
    cmp dword [r10 + rax*8], edx
    je .h
    cmp dword [r10 + rax*8], 0
    je .e
    inc eax
    and eax, 0x1FFF
    jmp .p
.e:
    cmp dword R(BU), 7000
    jae .s
    inc dword R(BU)
    mov dword [r10 + rax*8], edx
.h:
    inc dword [r10 + rax*8 + 4]
.s:
    pop rdx
    pop rcx
    pop rax
    pop r10
    pop r8
    add r11, rcx
    lea r9, [rax + rcx + 2]
    jmp 0xF8EDED

times 0x300-($-$$) db 0xCC
; ---- switch tail (orig at 0xF92EEC: lea r9,[r11+rcx+2] / add r11,rcx / jmp 0xF8EDED); eax = switch value
br_d:
    push r8
    push r10
    push rax
    push rcx
    push rdx
    mov r10, rcx
    mov r8, r11
    mov ecx, eax                 ; switch value
    mov rax, [rbp - 0x4B8]
    cmp dword R(BEN), 0
    je .s
    xor edx, edx
    cmp rax, R(MAINPROG)
    je .pg
    mov edx, 0x80000000
    cmp rax, R(MAINPROG2)
    jne .s
.pg:
    sub r8, [rax + 0xE8]
    or edx, r8d                  ; key = operand offset | program bit
    mov eax, edx
    xor eax, r10d
    imul eax, eax, 0x9E3779B1
    shr eax, 22
    lea r8, R(SWTAB)
.p:
    mov r9d, eax
    shl r9d, 4
    cmp dword [r8 + r9], edx
    jne .ne
    cmp dword [r8 + r9 + 4], r10d
    je .h
.ne:
    cmp dword [r8 + r9], 0
    je .e
    inc eax
    and eax, 0x3FF
    jmp .p
.e:
    cmp dword R(SU2), 900
    jae .s
    inc dword R(SU2)
    mov dword [r8 + r9], edx
    mov dword [r8 + r9 + 4], r10d
.h:
    mov dword [r8 + r9 + 12], ecx
    inc dword [r8 + r9 + 8]
.s:
    pop rdx
    pop rcx
    pop rax
    pop r10
    pop r8
    lea r9, [r11 + rcx + 2]
    add r11, rcx
    jmp 0xF8EDED
