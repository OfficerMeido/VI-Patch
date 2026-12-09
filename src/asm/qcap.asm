; Fire-request flag capture (diagnostic): in the gun update 0x7BBC3A0 at 0x7BBC3C3 (or byte [rdi+0xC4],0x20; rdi = gun
; object) jump here. Only a gun whose fire-request byte is set (a real shot) is taken. Stores gun + 0x370 - 0x1020 at 0xE811F10 so that vi_probe firewatch (watches [ptr + 0x1020] and
; [ptr + 0x1018]) watches the fire-request byte +0x370 (and +0x368).
bits 64
default rel
org 0xE811E60
%define R(x) [rel qc + ((x) - 0xE811E60)]
qc: cmp byte [rdi + 0x370], 0
    je .s
    lea r11, [rdi + 0x370 - 0x1020]
    mov R(0xE811F10), r11
.s:     or byte [rdi + 0xC4], 0x20
    jmp 0x7BBC3CA
