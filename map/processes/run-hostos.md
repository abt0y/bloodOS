---
type: process
status: verified
checked: 2026-12-30
revision: f189ace0beaff8a7c87f0e03357d704b48f9b594
consumes: []
produces: []
description: Build the hosted package and execute the generated binary.
---

# Run hosted OS

`./run.sh` builds `hostos.main` from `hostos/` and replaces the shell process with `hostos.bin`.

## Input → Movement → Output

The input is the `hostos` Blood package and optional command arguments; the script loads the shared toolchain, builds the binary, then executes it (`run.sh:1-8`). Output is the interactive or scripted hosted OS session.

## Why this shape

`run.sh` resolves its own directory before changing into `hostos/`, so it works when invoked outside the repository root.

## Steps

1. Source `scripts/blood-env.sh` (`run.sh:4-5`).
2. Build `hostos.main` to root `hostos.bin` (`run.sh:6-7`).
3. Execute `hostos.bin` with the caller's arguments (`run.sh:8`).

## If you change this

- **Hits:** `hostos/package.blood`, `hostos/main.blood`, and docs that call `./run.sh`.
- **Does not hit:** `bare/build.sh`.

## Surfaces

| Surface | Role |
|---|---|
| `run.sh` | Entry command |
| `hostos.bin` | Generated output, ignored by Git |

## See

- Objects: [Hosted OS](../objects/runtime/hosted-os.md), [Toolchain and scripts](../objects/tooling/toolchain-and-scripts.md)
- Source: `run.sh`
