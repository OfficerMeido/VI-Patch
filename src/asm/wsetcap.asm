; Weapon-set capture (diagnostic): in 0x1EBE520 at 0x1EBE8C0 (mov rbx,[r13+0x198]) jump here and keep the pointer
; (the ped's weapon list / allowed-set object, [+0xC] = allowed-set hash) at PTR.
bits 64
default rel
org 0xE811E40
PTRW equ 0xE811F20
%define R(x) [rel ws + ((x) - 0xE811E40)]
ws: mov rbx, [r13 + 0x198]
    mov R(PTRW), rbx
    jmp 0x1EBE8C7
