.section .multiboot, "a"
.align 4
.long 0x1BADB002, 0, -(0x1BADB002)
.text
.code32
.globl _start
_start:
  mov $stack_top, %esp
  mov $pdpt, %eax; or $3, %eax; mov %eax, pml4
  mov $pd, %eax; or $3, %eax; mov %eax, pdpt
  mov $0, %ecx
1: mov %ecx, %eax; shl $21, %eax; or $0x83, %eax; mov %eax, pd(,%ecx,8); inc %ecx; cmp $512, %ecx; jne 1b
  mov %cr4, %eax; or $0x620, %eax; mov %eax, %cr4        /* PAE + SSE */
  mov $pml4, %eax; mov %eax, %cr3
  mov $0xC0000080, %ecx; rdmsr; or $0x100, %eax; wrmsr   /* long mode */
  mov %cr0, %eax; and $~4, %eax; or $0x80000002, %eax; mov %eax, %cr0
  lgdt gdtr
  ljmp $8, $long_mode
.code64
long_mode:
  mov $16, %ax; mov %ax, %ds; mov %ax, %es; mov %ax, %ss
  mov $stack_top, %rsp
  call start64
  mov $0xf4, %dx; mov $0x10, %al; out %al, %dx           /* leave QEMU */
2: hlt; jmp 2b
.globl outb
outb:
  mov %di, %dx; mov %sil, %al; out %al, %dx; ret
.section .rodata
.align 8
gdt: .quad 0, 0x00209A0000000000, 0x0000920000000000
gdtr: .word 23; .long gdt
.section .bss
.align 4096
pml4: .skip 4096
pdpt: .skip 4096
pd:   .skip 4096
.skip 65536
stack_top:
