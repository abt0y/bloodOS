ENTRY(_start)
SECTIONS {
  . = 1M;
  .text : { KEEP(*(.multiboot)) *(.text*) }
  .rodata : { *(.rodata*) }
  .tdata : { __tdata_start = .; *(.tdata*) __tdata_end = .; }
  .tbss : { *(.tbss*) }
  __tls_size = SIZEOF(.tdata) + SIZEOF(.tbss);
  .data : { *(.data*) *(.got*) }
  .bss : { *(.bss*) *(COMMON) }
}
