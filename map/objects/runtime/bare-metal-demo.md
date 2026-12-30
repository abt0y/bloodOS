---
type: object
cluster: runtime
universe: live
status: verified
checked: 2026-12-30
revision: f189ace0beaff8a7c87f0e03357d704b48f9b594
entity: bare/package.blood
description: Freestanding Blood static library linked with an assembly boot stub and run under QEMU.
---

# Bare-metal demo

The `bare` package is a freestanding demonstration separate from the hosted `hostos` program.

## Why this shape

The build links the Blood static library with a boot stub and C support, then executes the image in QEMU (`bare/build.sh:1-15`).

## Shape

- `bare/package.blood` declares FFI symbols `outb` and `kmain` (`bare/package.blood:1-5`).
- `bare/build.sh` depends on `../scripts/blood-env.sh`, GNU assembler/linker utilities, and `qemu-system-x86_64` (`bare/build.sh:4-15`).

## Connected to

- **owns:** the bare-metal demo boot/build path.
- **owned-by:** the `bare` package and its `link.ld`, `boot.S`, and `stubs.c`.
- **joins:** shared Blood toolchain environment.
- **looks-like-but-is-not:** hosted `hostos`, which does not boot through QEMU or hardware.

## If you change this

- **Hits:** `bare/build.sh`, `bare/README.md`, and the QEMU invocation.
- **Does not hit:** `run.sh` or the hosted OS runtime unless shared toolchain setup changes.

## Surfaces

| Surface | Role |
|---|---|
| `bare/build.sh` | Builds, links, and runs |
| QEMU | Executes the demo image |

## See

- Source: `bare/package.blood`, `bare/build.sh`, `bare/boot.S`, `bare/link.ld`, `bare/stubs.c`
- Process: [build-bare](../../processes/build-bare.md)
