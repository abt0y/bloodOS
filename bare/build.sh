#!/usr/bin/env bash
# Build a Blood program with no operating system under it, then boot it in QEMU.
set -e
cd "$(dirname "$0")"
. ../scripts/blood-env.sh
BLOOD_CPU=generic blood build . --emit staticlib -o libbare.a
as --64 boot.S -o boot.o
gcc -c -O2 -ffreestanding -fno-stack-protector -fno-pic -mno-red-zone -fno-builtin -w stubs.c -o stubs.o
ld -nostdlib -static --no-warn-rwx-segments -z noexecstack --gc-sections -T link.ld boot.o stubs.o libbare.a -o kernel64.elf
objcopy -O elf32-i386 kernel64.elf kernel.elf
command -v qemu-system-x86_64 >/dev/null || { echo "install it: sudo pacman -S --needed qemu-system-x86"; exit 1; }
status=0
timeout --foreground 60 qemu-system-x86_64 -kernel kernel.elf -display none -serial stdio -monitor none -no-reboot \
  -cpu qemu64 -device isa-debug-exit,iobase=0xf4,iosize=0x04 </dev/null || status=$?
[ "$status" = 33 ] && echo "bare-metal run OK" || { echo "failed (qemu status $status)"; exit 1; }
