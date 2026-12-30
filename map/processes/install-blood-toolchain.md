---
type: process
status: verified
checked: 2026-12-30
revision: f189ace0beaff8a7c87f0e03357d704b48f9b594
consumes: []
produces: []
description: Install an upstream Blood compiler release after checksum and archive checks.
---

# Install Blood toolchain

`scripts/install.sh` installs an external Blood compiler toolchain under `$HOME/.blood` or a caller-selected root (`scripts/install.sh:1-19`, `33-43`).

## Input → Movement → Output

The input is an upstream release archive and its checksum metadata, obtained remotely or supplied locally. The script validates these before publishing a toolchain into the selected install root.

## Why this shape

The installer is separate from project-local `.blood/`; it does not change this repository's pinned toolchain.

## Steps

1. Choose a version/repository or pass a local archive with checksums (`scripts/install.sh:33-43`).
2. The script validates the release/archive and stages installation before publishing (`scripts/install.sh:10-19`).

## If you change this

- **Hits:** `scripts/install.sh` and the installed user toolchain root.
- **Does not hit:** the checked-in `.blood/` unless its consumer configuration is changed separately.

## Surfaces

| Surface | Role |
|---|---|
| Developer | Runs the optional installer |
| `$HOME/.blood` | Default install destination |

## See

- Objects: [Toolchain and scripts](../objects/tooling/toolchain-and-scripts.md)
- Source: `scripts/install.sh`
