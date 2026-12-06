; Dismemberment 25% / 50% / 100% (XML): bullet cut chance = max(game chance, IMM). Text cave 0x8F6AB60 (code only, no data).
; site 0x50F36D2 -> jmp here. Build: nasm -DIMM=0x3e800000 (0.25), 0x3f000000 (0.5) or 0x3f800000 (1.0)
; 1.9.5 (issue #186): only hits from a real weapon ([event+0x78] != 0) are raised; bleeding / fall keep the game chance.
BITS 64
ORG 0x8F6AB60
    lea rsp, [rsp-128]
    push rax
    mov rax, [rbp-0x150]
    test rax, rax
    jz .skip
    cmp dword [rax+0x78], 0
    je .skip
    mov eax, IMM
    vmovd xmm1, eax
    vmaxss xmm0, xmm0, xmm1
.skip:
    pop rax
    lea rsp, [rsp+128]
    vxorps xmm1, xmm1, xmm1
    vucomiss xmm0, xmm1
    jmp 0x50F36DA
