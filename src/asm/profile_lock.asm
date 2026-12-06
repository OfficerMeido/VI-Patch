; No criminal profile (PROFILE.md): the profile score [entry+0x144] never goes below 0 -> always Professional (tier 7).
; Site 0x5E29B10 (crime update 0x5E29810 saves the new score: vmovss [r14+0x144],xmm1, 9 B) -> here.
; XML only. 0 is the score of a new game, so saves stay normal. An old low score drops to 0 at the first crime.
; Game code pages are execute-only (ELF text p_flags = 1): a cave must never READ data from the text cave area.
; The zero lives on the stack (the crime updater is non-leaf: no red zone in use).
BITS 64
ORG 0x8F6ABA0
    push 0
    vmaxss xmm1, xmm1, [rsp]
    lea rsp, [rsp+8]
    vmovss [r14+0x144], xmm1
    jmp 0x5E29B19
; Second line (no cave): tier fn 0x1642630, site 0x1642672 `0f8615010000` (jbe 0x164278D, score >= 0 path) ->
; `e91601000090` (jmp 0x164278D; nop): every score reads as tier 7 Professional. Writes no memory, nothing goes to the save.
; Fourth line (no cave): GET level native 0x6CB1A90, 0x6CB1ABA `48638048010000` (movsxd rax,[rax+0x148]) -> `31c00f1f440000`
; (xor eax,eax; nop5). Level [entry+0x148] 1..3 = Psychopathic stages the menu shows instead of the score tier (script
; databinding: level 0 -> tier icon, 1/2/3 -> icons 5/6/7). LeonidaLoader / scripts raise it. Reads 0 -> menu uses the tier.
