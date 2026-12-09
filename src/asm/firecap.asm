; Fire-event holder capture (diagnostic): in 0x2425D50 after the holder lookup (0x2425D89: mov rdi,rax / mov r15,rax)
; jump here; when the holder has pending fire events (byte [+0x1020] != 0) its address is kept at PTR for vi_probe.
bits 64
default rel
org 0xE811E00
PTR equ 0xE811F10
CNT equ 0xE811F18
%define R(x) [rel fc + ((x) - 0xE811E00)]
fc: mov rdi, rax
    mov r15, rax
    cmp byte [rax + 0x1020], 0
    je .b
    mov R(PTR), rax
    inc dword R(CNT)
.b: jmp 0x2425D8F
