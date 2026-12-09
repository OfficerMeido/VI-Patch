; Counts nonzero writes of the fire-request byte +0x370 per writer site (diagnostic). Flags and the red zone are kept. Only writes to the player gun (pointer from qcap at 0xE811F10) are counted.
bits 64
default rel
org 0xE81D000
%define R(x) [rel p0 + ((x) - 0xE81D000)]
p0:
    db 0x41,0xc6,0x85,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r13 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s0
    cmp byte [r11], 0
    je .s0
    inc dword R(0xE81E000)
.s0:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0xEEA12B
p1:
    db 0xc6,0x87,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rdi + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s1
    cmp byte [r11], 0
    je .s1
    inc dword R(0xE81E004)
.s1:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x188E2E4
p2:
    db 0xc6,0x87,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rdi + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s2
    cmp byte [r11], 0
    je .s2
    inc dword R(0xE81E008)
.s2:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x1891C37
p3:
    db 0xc6,0x83,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s3
    cmp byte [r11], 0
    je .s3
    inc dword R(0xE81E00C)
.s3:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x1AEF8D5
p4:
    db 0xc6,0x83,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s4
    cmp byte [r11], 0
    je .s4
    inc dword R(0xE81E010)
.s4:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x1AF2FEF
p5:
    db 0x88,0x83,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s5
    cmp byte [r11], 0
    je .s5
    inc dword R(0xE81E014)
.s5:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x1F357CB
p6:
    db 0x88,0x86,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rsi + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s6
    cmp byte [r11], 0
    je .s6
    inc dword R(0xE81E018)
.s6:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x2194504
p7:
    db 0x41,0xc6,0x87,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r15 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s7
    cmp byte [r11], 0
    je .s7
    inc dword R(0xE81E01C)
.s7:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x2C8012D
p8:
    db 0x88,0x83,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s8
    cmp byte [r11], 0
    je .s8
    inc dword R(0xE81E020)
.s8:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x2ECAEED
p9:
    db 0x88,0x8b,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s9
    cmp byte [r11], 0
    je .s9
    inc dword R(0xE81E024)
.s9:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x2ECAF54
p10:
    db 0x88,0x83,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s10
    cmp byte [r11], 0
    je .s10
    inc dword R(0xE81E028)
.s10:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x2ECCB99
p11:
    db 0x88,0x83,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s11
    cmp byte [r11], 0
    je .s11
    inc dword R(0xE81E02C)
.s11:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x2ECCCAF
p12:
    db 0x88,0x83,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s12
    cmp byte [r11], 0
    je .s12
    inc dword R(0xE81E030)
.s12:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x2EE4F90
p13:
    db 0x88,0x8f,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rdi + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s13
    cmp byte [r11], 0
    je .s13
    inc dword R(0xE81E034)
.s13:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x3C63DE3
p14:
    db 0x88,0x8b,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s14
    cmp byte [r11], 0
    je .s14
    inc dword R(0xE81E038)
.s14:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x3DE35CB
p15:
    db 0x88,0x87,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rdi + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s15
    cmp byte [r11], 0
    je .s15
    inc dword R(0xE81E03C)
.s15:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x409BC73
p16:
    db 0x41,0x88,0x86,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r14 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s16
    cmp byte [r11], 0
    je .s16
    inc dword R(0xE81E040)
.s16:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x4735B87
p17:
    db 0x41,0xc6,0x85,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r13 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s17
    cmp byte [r11], 0
    je .s17
    inc dword R(0xE81E044)
.s17:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x4BE4148
p18:
    db 0x88,0x83,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s18
    cmp byte [r11], 0
    je .s18
    inc dword R(0xE81E048)
.s18:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x4FF2B22
p19:
    db 0x88,0x93,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s19
    cmp byte [r11], 0
    je .s19
    inc dword R(0xE81E04C)
.s19:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x5499C7F
p20:
    db 0x41,0xc6,0x86,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r14 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s20
    cmp byte [r11], 0
    je .s20
    inc dword R(0xE81E050)
.s20:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x585388B
p21:
    db 0x88,0x87,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rdi + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s21
    cmp byte [r11], 0
    je .s21
    inc dword R(0xE81E054)
.s21:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x59AE2E8
p22:
    db 0x88,0x83,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s22
    cmp byte [r11], 0
    je .s22
    inc dword R(0xE81E058)
.s22:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x716643E
p23:
    db 0x41,0xc6,0x87,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r15 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s23
    cmp byte [r11], 0
    je .s23
    inc dword R(0xE81E05C)
.s23:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x7175B1E
p24:
    db 0x41,0xc6,0x87,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r15 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s24
    cmp byte [r11], 0
    je .s24
    inc dword R(0xE81E060)
.s24:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x7179B9B
p25:
    db 0x41,0xc6,0x86,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r14 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s25
    cmp byte [r11], 0
    je .s25
    inc dword R(0xE81E064)
.s25:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x71926E5
p26:
    db 0x41,0xc6,0x85,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r13 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s26
    cmp byte [r11], 0
    je .s26
    inc dword R(0xE81E068)
.s26:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x71C378B
p27:
    db 0x41,0xc6,0x85,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r13 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s27
    cmp byte [r11], 0
    je .s27
    inc dword R(0xE81E06C)
.s27:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x71C7F08
p28:
    db 0x88,0x87,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rdi + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s28
    cmp byte [r11], 0
    je .s28
    inc dword R(0xE81E070)
.s28:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x7517C32
p29:
    db 0x88,0x83,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rbx + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s29
    cmp byte [r11], 0
    je .s29
    inc dword R(0xE81E074)
.s29:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x752303F
p30:
    db 0x41,0xc6,0x86,0x70,0x03,0x00,0x00,0x01
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r14 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s30
    cmp byte [r11], 0
    je .s30
    inc dword R(0xE81E078)
.s30:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x7973F12
p31:
    db 0x88,0x87,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rdi + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s31
    cmp byte [r11], 0
    je .s31
    inc dword R(0xE81E07C)
.s31:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x79C7738
p32:
    db 0x88,0x87,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [rdi + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s32
    cmp byte [r11], 0
    je .s32
    inc dword R(0xE81E080)
.s32:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x7A0D17A
p33:
    db 0x41,0x88,0x8e,0x70,0x03,0x00,0x00
    lea rsp, [rsp - 128]
    pushfq
    push r11
    push r10
    lea r11, [r14 + 0x370]
    mov r10, R(0xE811F10)
    add r10, 0x1020
    cmp r11, r10
    jne .s33
    cmp byte [r11], 0
    je .s33
    inc dword R(0xE81E084)
.s33:
    pop r10
    pop r11
    popfq
    lea rsp, [rsp + 128]
    jmp 0x7A0D798
