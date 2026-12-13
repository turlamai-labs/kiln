/* QEMU mps2-an386 test subset of the model's memory. Not a physical BSP. */
ENTRY(Reset_Handler)
MEMORY {
  FLASH (rx) : ORIGIN = 0x00000000, LENGTH = 16K
  RAM (rw) : ORIGIN = 0x20000000, LENGTH = 4K
}
SECTIONS {
  .isr_vector : { KEEP(*(.isr_vector)) } > FLASH
  .text : { *(.text .text.*) *(.rodata .rodata.*) } > FLASH
  .ARM.exidx : { *(.ARM.exidx*) } > FLASH
  .data : ALIGN(4) {
    __data_start = .;
    *(.data .data.*)
    . = ALIGN(4);
    __data_end = .;
  } > RAM AT> FLASH
  __data_load = LOADADDR(.data);
  .bss (NOLOAD) : ALIGN(4) {
    __bss_start = .;
    *(.bss .bss.*) *(COMMON)
    . = ALIGN(4);
    __bss_end = .;
  } > RAM
  __stack_top = ORIGIN(RAM) + LENGTH(RAM);
  __stack_bottom = __stack_top - 512;
}
ASSERT(ADDR(.isr_vector) == ORIGIN(FLASH), "vector origin mismatch")
ASSERT(SIZEOF(.isr_vector) == 64, "vector size mismatch")
ASSERT((__stack_top & 7) == 0, "stack alignment")
ASSERT(__bss_end <= __stack_bottom, "RAM overlaps reserved stack")
ASSERT((__data_start & 3) == 0 && (__data_load & 3) == 0, "data alignment")
