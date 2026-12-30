---
type: process
status: verified
checked: 2026-12-30
revision: f189ace0beaff8a7c87f0e03357d704b48f9b594
consumes: []
produces: []
description: Build and boot the freestanding demo under QEMU.
---

# Build bare demo

`bare/build.sh` builds a static Blood library, links it with boot/support objects, and runs it in `qemu-system-x86_64` (`bare/build.sh:1-15`).

## Input → Movement → Output

Inputs are `bare/` sources, the shared Blood environment, GNU build tools, and QEMU. The process emits ELF/library intermediates and reports whether the QEMU debug-exit status indicates success.

## Why this shape

The script uses `BLOOD_CPU=generic` for the freestanding library and a custom linker script, separate from the hosted OS build.

## Steps

1. Load `../scripts/blood-env.sh` and build `bare` as a static library (`bare/build.sh:4-6`).
2. Assemble, compile C support, and link using `bare/link.ld` (`bare/build.sh:7-10`).
3. Run with QEMU and require status `33` (`bare/build.sh:11-15`).

## If you change this

- **Hits:** `bare/package.blood`, `boot.S`, `link.ld`, `stubs.c`, and QEMU prerequisites.
- **Does not hit:** `run.sh` and hosted `hostos.bin`.

## Surfaces

| Surface | Role |
|---|---|
| `bare/build.sh` | Build and run entry |
| QEMU | Executes image |

## See

- Objects: [Bare-metal demo](../objects/runtime/bare-metal-demo.md), [Toolchain and scripts](../objects/tooling/toolchain-and-scripts.md)
- Source: `bare/build.sh`
