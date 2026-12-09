; Callback-slot capture (diagnostic): the engine's script-callback call at 0x8A8B270 (call [rax+rbx+0xD8]) jumps
; here. The thread (r13), slot address (rax+rbx) and slot function are saved as "last" before the call, so the
; call trace can copy them when the script function 0x1CB7FC starts.
bits 64
default rel
org 0xE820F80
LTHR  equ 0xE820320
LSLOT equ 0xE820328
LFN   equ 0xE820330
%define R(x) [rel sc + ((x) - 0xE820F80)]
sc:
    lea r11, [rax + rbx]
    mov R(LSLOT), r11
    mov R(LTHR), r13
    mov r10, [r11 + 0xD8]
    mov R(LFN), r10
    call [rax + rbx + 0xD8]
    jmp 0x8A8B277
