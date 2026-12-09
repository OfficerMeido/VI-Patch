; 0xE81F8D0 (hand-encoded, bytes in vipatch.c TC_HEX): 0xD4E860 shot-cycle transition condition (thunk to [rdi]->0x50)
; answers yes when the control object's ped ([rdi+8]) is the player; others run the original thunk.
;   mov rax,[rdi+8]; cmp rax,[rip->0xDCDBCB0]; jne orig
;   lock inc dword [rip->0xE81F90C]; mov al,1; ret
; orig: mov rax,[rdi]; mov rax,[rax+0x50]; jmp rax
