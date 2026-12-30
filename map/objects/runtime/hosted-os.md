---
type: object
cluster: runtime
universe: live
status: verified
checked: 2026-12-30
revision: f189ace0beaff8a7c87f0e03357d704b48f9b594
entity: hostos/package.blood
description: Hosted shell, scheduler, and in-memory filesystem compiled as one Linux program.
---

# Hosted OS

The `hostos` package builds BloodOS as a single hosted program, not a bootable kernel.

## Why this shape

The package entry is `hostos.main`; `run.sh` builds that entry and launches the resulting `hostos.bin`.

## Shape

- `hostos/package.blood` declares the package and entry (`hostos/package.blood:1-5`).
- `hostos/main.blood` runs the kernel loop and reads/writes host standard I/O (`hostos/main.blood:1-40`).
- Kernel, shell, VFS, and userland are within `hostos/`; the README describes the hosted/cooperative limits (`README.md:20-31`).

## Connected to

- **owns:** the hosted scheduler, shell, VFS, and userland.
- **owned-by:** the `hostos` package.
- **joins:** `.blood/` toolchain and `scripts/blood-env.sh`.
- **looks-like-but-is-not:** `bare/`, which builds a separate freestanding demo and boots it in QEMU.

## If you change this

- **Hits:** `run.sh`, `verify.sh`, the hosted OS tests, and the hosted usage documentation.
- **Does not hit:** the independent `bare/` linker and boot path unless shared Blood/toolchain setup changes.

## Surfaces

| Surface | Role |
|---|---|
| `run.sh` | Builds and launches |
| `verify.sh` | Checks and tests |
| User | Runs the shell and scripted demo |

## See

- Source: `hostos/package.blood`, `hostos/main.blood`, `hostos/kernel.blood`, `hostos/shell.blood`, `hostos/vfs.blood`, `hostos/user.blood`
- Process: [run-hostos](../../processes/run-hostos.md), [verify-project](../../processes/verify-project.md)
