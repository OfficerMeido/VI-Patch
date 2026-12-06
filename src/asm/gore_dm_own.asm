; Dismemberment row (payload, own block): bullet cut chance = max(game chance, DM_CH). GORE.md / issue #170.
; site 0x50F36D2 (vxorps xmm1,xmm1,xmm1 ; vucomiss xmm0,xmm1) -> jmp here. DM_CH (float 0..1) is written by dm_tick.
; 1.9.5 (issue #186): only hits from a real weapon ([event+0x78] != 0) are raised. Bleeding and fall damage have 0 there
; (probe round 5), they keep the game chance (0), so downed peds no longer lose the head while bleeding / being looted.
BITS 64
ORG 0xE803000
%define DM_CH 0xE803038
    lea rsp, [rsp-128]
    push rcx
    mov rcx, [rbp-0x150]
    test rcx, rcx
    jz .z
    cmp dword [rcx+0x78], 0
.z:
    pop rcx
    lea rsp, [rsp+128]
    je .skip
    vmaxss xmm0, xmm0, [rel $$ + (DM_CH - 0xE803000)]
.skip:
    vxorps xmm1, xmm1, xmm1
    vucomiss xmm0, xmm1
    jmp 0x50F36DA
