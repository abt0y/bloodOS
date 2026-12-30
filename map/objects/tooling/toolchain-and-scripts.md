---
type: object
cluster: tooling
universe: live
status: verified
checked: 2026-12-30
revision: f189ace0beaff8a7c87f0e03357d704b48f9b594
entity: scripts/blood-env.sh
description: Shared Blood 0.0.23 installation and shell path helpers.
---

# Toolchain and scripts

The checked-in `.blood/` toolchain and `scripts/blood-env.sh` provide Blood commands to the package and build scripts.

## Why this shape

The environment helper resolves the repository root from its own path, prepends `.blood/bin`, and selects the system Clang (`scripts/blood-env.sh:1-10`, `33-43`).

## Shape

- `.blood/toolchains/v0.0.23/` contains the pinned toolchain used by `doctor.sh` (`doctor.sh:11-15`).
- `scripts/compat/` supplies QEMU wrappers for CPUs that cannot run the x86-64-v3 binary (`scripts/blood-env.sh:11-31`).
- `scripts/install.sh` is a separate installer for external Blood toolchain releases (`scripts/install.sh:1-19`).

## Connected to

- **owns:** toolchain selection and compatibility wrappers.
- **owned-by:** this repository's scripts and package build/test commands.
- **joins:** `hostos/`, `blood-demo/`, `trial/`, `neg/`, and `bare/`.
- **looks-like-but-is-not:** a project-wide JavaScript or Gradle build configuration; neither exists in the tracked tree.

## If you change this

- **Hits:** `run.sh`, `verify.sh`, `doctor.sh`, `bare/build.sh`, `neg/run-negative.sh`, and package edit instructions.
- **Does not hit:** PWA/Android build paths; their available files are local release artifacts, not tracked source/configuration.

## Surfaces

| Surface | Role |
|---|---|
| `scripts/blood-env.sh` | Selects Blood and Clang |
| `scripts/install.sh` | Optional external toolchain installation |
| Root and package shell scripts | Consume the helper through relative paths |

## See

- Source: `scripts/blood-env.sh`, `scripts/install.sh`, `doctor.sh`, `run.sh`, `verify.sh`, `bare/build.sh`, `neg/run-negative.sh`
- Process: [install-blood-toolchain](../../processes/install-blood-toolchain.md)
