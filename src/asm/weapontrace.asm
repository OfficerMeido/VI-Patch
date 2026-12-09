; Weapon trace (diagnostic, VI-Patch payload only). Counts which script natives run, by the return address of
; their script lock call. Hook: the game's recursive lock 0x1050, 9-byte instruction at 0x1069
; (mov rax, fs:[0]) -> jmp here + 4 nop. Only calls on the script mutex 0xE6B6F10 are counted.
; Registers: rdi = mutex, rbp = frame (return address at [rbp+8]); rax / r10 / r11 / flags are free here.
bits 64
default rel
org 0xE820000
MUTEX equ 0xE6B6F10
EN    equ 0xE820100          ; u32 1 = counting
USED  equ 0xE820104          ; u32 table entries in use
TAB   equ 0xE821000          ; 8192 x {u32 rva, u32 count}
IMG0  equ 0x0
cave:
    lea r11, [rel cave + (MUTEX - 0xE820000)]
    cmp rdi, r11
    jne .done
    cmp dword [rel cave + (EN - 0xE820000)], 0
    je .done
    mov rax, [rbp + 8]
    lea r10, [rel cave + (IMG0 - 0xE820000)]
    sub rax, r10
    mov r10d, eax
    imul eax, eax, 0x9E3779B1
    shr eax, 19
    lea r11, [rel cave + (TAB - 0xE820000)]
.probe:
    cmp dword [r11 + rax*8], r10d
    je .hit
    cmp dword [r11 + rax*8], 0
    je .empty
    inc eax
    and eax, 0x1FFF
    jmp .probe
.empty:
    cmp dword [rel cave + (USED - 0xE820000)], 6000
    jae .done
    inc dword [rel cave + (USED - 0xE820000)]
    mov dword [r11 + rax*8], r10d
.hit:
    inc dword [r11 + rax*8 + 4]
.done:
    mov rax, [fs:0]
    jmp 0x1072
