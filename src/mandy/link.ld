/* Combat Ready Mandy: all sections in one block inside the payload's own memory block (RVA 0xE808000, runtime 0xEC08000).
   Order = the order of the old per-cave link script; .text.b first (its first function is the call target of the hook at 0x707C29B),
   .text.gd = "guard" (target of the jump at 0x6038F5F). */
MEMORY { M (rx) : ORIGIN = 0xec08000, LENGTH = 0x2000 }
SECTIONS {
 .textb : { *(.text.b) } > M
 .textc : { *(.text.c) } > M
 .textd : { *(.text.d) } > M
 .texte : { *(.text.e) } > M
 .textf : { *(.text.f) } > M
 .textg : { *(.text.g) } > M
 .texth : { *(.text.h) } > M
 .texti : { *(.text.i) } > M
 .textj : { *(.text.j) } > M
 .textk : { *(.text.gd) *(.text.z) } > M
 .textl : { *(.text.y) } > M
 .texta : { *(.text.entry) *(.text) } > M
 .rodata_bad : { *(.rodata*) *(.data*) *(.bss*) *(.sdata*) } > M
 /DISCARD/ : { *(.comment) *(.note*) *(.eh_frame*) }
}
ENTRY(entry)
