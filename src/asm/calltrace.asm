; Call trace (diagnostic): every script function entry, in every script program, is counted in CTAB
; (8192 x {u32 key, u32 count}; key = (program >> 20 & 0xFF) << 24 | function offset), emptied every 0.5 s.
; Two entry stubs: the VM's two function-entry handlers 0xF90EB6 and 0xF902FE jump here.
bits 64
default rel
org 0xE820B00
CEN  equ 0xE820278
CU   equ 0xE82027C
CTAB equ 0xE821000
WL2  equ 0xE83A000          ; 512 x u32 function keys whose callers are recorded
RTAB equ 0xE83A800          ; 512 x {u32 key, u32 caller key, u32 count, u32 pad}
RU   equ 0xE82028C
KCNT equ 0xE820298          ; entries of function 0x1CB7FC
KSTK equ 0xE8202A0          ; native return addresses (rbp chain) at its last entry, 12 x u64
%define R(x) [rel ct_a + ((x) - 0xE820B00)]
; ---- entry handler 0xF90EB6 (orig: mov rbx,[rbp-0x498] / mov ecx,edx / mov r15,rdx), back to 0xF90EC2
ct_a:
    mov rbx, [rbp - 0x498]
    mov ecx, edx
    mov r15, rdx
    call rec
    jmp 0xF90EC2
; ---- entry handler 0xF902FE (orig: mov r13,[rbp-0x498] / movzx ecx,dl / mov edx,1), back to 0xF9030D
ct_b:
    mov r13, [rbp - 0x498]
    movzx ecx, dl
    mov edx, 1
    call rec
    jmp 0xF9030D
rec:                             ; preserves every register and flags-insensitive callers
    pushfq
    push rax
    push rcx
    push rdx
    push r8
    push r10
    cmp dword R(CEN), 0
    je .x
    mov r8, [rbp - 0x4B8]        ; program
    mov rax, r11
    sub rax, [r8 + 0xE8]
    sub eax, 2                   ; function offset
    and eax, 0xFFFFFF
    shr r8, 20
    and r8d, 0xFF
    shl r8d, 24
    or eax, r8d                  ; key
    mov edx, eax
    imul eax, eax, 0x9E3779B1
    shr eax, 19
    lea r10, R(CTAB)
.p:
    cmp dword [r10 + rax*8], edx
    je .h
    cmp dword [r10 + rax*8], 0
    je .e
    inc eax
    and eax, 0x1FFF
    jmp .p
.e:
    cmp dword R(CU), 7000
    jae .c
    inc dword R(CU)
    mov dword [r10 + rax*8], edx
.h:
    inc dword [r10 + rax*8 + 4]
.c:                              ; caller capture for listed functions (matched on function offset only)
    mov eax, edx
    and eax, 0xFFFFFF
    cmp eax, 0x1CB7FC            ; top of the equip callback chain: record the native call chain
    jne .nk
    push rbx
    push rsi
    inc dword R(KCNT)
    mov rbx, rbp
    xor ecx, ecx
    lea rsi, R(KSTK)
.k:
    mov rax, [rbx + 8]
    mov [rsi + rcx*8], rax
    mov rax, [rbx]
    cmp rax, rbx
    jbe .kd
    lea r8, [rbx + 0x100000]
    cmp rax, r8
    jae .kd
    mov rbx, rax
    inc ecx
    cmp ecx, 12
    jb .k
.kd:
    mov rax, R(0xE820320)        ; last engine callback slot (thread, slot, function) -> KSLOT
    mov R(0xE820338), rax
    mov rax, R(0xE820328)
    mov R(0xE820340), rax
    mov rax, R(0xE820330)
    mov R(0xE820348), rax
    mov rsi, R(0xE820328)        ; snapshot the slot (0x148 bytes) at this moment -> 0xE820E00
    test rsi, rsi
    jz .ks
    lea rbx, R(0xE820E00)
    xor ecx, ecx
.kc:
    mov rax, [rsi + rcx*8]
    mov [rbx + rcx*8], rax
    inc ecx
    cmp ecx, 0x29
    jb .kc
.ks:
    pop rsi
    pop rbx
    mov eax, edx
    and eax, 0xFFFFFF
.nk:
    push rdx
    mov edx, eax
    imul eax, eax, 0x9E3779B1
    shr eax, 23                  ; 512 slots
    lea r10, R(WL2)
.w:
    cmp dword [r10 + rax*4], edx
    je .wl0
    cmp dword [r10 + rax*4], 0
    je .x0
    inc eax
    and eax, 0x1FF
    jmp .w
.x0:
    pop rdx
    jmp .x
.wl0:
    pop rdx
    mov rax, [rbp - 0x498]       ; thread
    mov rax, [rax + 0x48]        ; frame
    mov rcx, [rax - 0x30]        ; caller program
    mov r8, [rax - 0x38]         ; caller return ip
    test rcx, rcx
    jz .x
    sub r8, [rcx + 0xE8]
    and r8d, 0xFFFFFF
    shr rcx, 20
    and ecx, 0xFF
    shl ecx, 24
    or r8d, ecx                  ; caller key
    mov eax, edx
    xor eax, r8d
    imul eax, eax, 0x9E3779B1
    shr eax, 23
    lea r10, R(RTAB)
.q:
    mov ecx, eax
    shl ecx, 4
    cmp dword [r10 + rcx], edx
    jne .qn
    cmp dword [r10 + rcx + 4], r8d
    je .qh
.qn:
    cmp dword [r10 + rcx], 0
    je .qe
    inc eax
    and eax, 0x1FF
    jmp .q
.qe:
    cmp dword R(RU), 480
    jae .x
    inc dword R(RU)
    mov dword [r10 + rcx], edx
    mov dword [r10 + rcx + 4], r8d
.qh:
    inc dword [r10 + rcx + 8]
.x:
    pop r10
    pop r8
    pop rdx
    pop rcx
    pop rax
    popfq
    ret
