#!/bin/sh
# Combat Ready Mandy ("Mandy replaces Lucia", Leonida method; PatchVer 23.18-w1 of the standalone PPSA38500.xml) relinked into ONE block of the
# payload's own memory block (RVA 0xE808000, runtime 0xEC08000; its state moved from 0xEBC7EC0 to 0xEC0A0C0 = RVA 0xE80A0C0). Same C source and
# flags as the XML build (mandy.c = mandy_leonida_swap.c with the state address changed), only the link script differs, so the code is the same.
# Then gen_mandy.py adds the group "Combat Ready Mandy" to ../patches.h. Run after breast/gen.py (it rewrites patches.h).
set -e
CF="-Os -ffreestanding -fno-builtin -fno-pic -fno-pie -mno-red-zone -fno-stack-protector -fcf-protection=none -fno-jump-tables -fno-strict-aliasing -fno-tree-loop-distribute-patterns -fno-asynchronous-unwind-tables -fno-unwind-tables -mno-avx -mcmodel=small -Wall -Wextra -Wno-unused-parameter"
gcc $CF -c mandy.c -o mandy.o 2>/dev/null
ld -T link.ld -o mandy.elf mandy.o
objcopy -O binary -j .textb -j .textc -j .textd -j .texte -j .textf -j .textg -j .texth -j .texti -j .textj -j .textk -j .textl -j .texta mandy.elf mandy.bin
ls -l mandy.bin
python3 gen_mandy.py
