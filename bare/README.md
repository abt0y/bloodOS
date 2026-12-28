# Blood on bare metal (experiment)

A small Blood program that boots with no operating system under it, in QEMU.

```sh
sudo pacman -S --needed clang gcc binutils qemu-system-x86
./bare/build.sh        # run from the project folder
```

You should see three lines from Blood, then `bare-metal run OK`.

- `kernel.blood`: the program. `boot.S` enters 64-bit mode. `stubs.c` stands in
  for the C library functions the Blood runtime asks for.
- This is a proof of concept, not a kernel: no interrupts, no keyboard, no
  threads, `free()` never reclaims memory, traps just halt, and it runs only via
  QEMU's `-kernel` loader.
- The stand-ins match Blood 0.0.23. A newer compiler may ask for other symbols.
