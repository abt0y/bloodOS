---
type: object
cluster: examples
universe: live
status: verified
checked: 2026-12-30
revision: f189ace0beaff8a7c87f0e03357d704b48f9b594
entity: blood-demo/package.blood
description: Small positive example packages and explicit compiler-rejection cases.
---

# Blood example and validation packages

`blood-demo/` and `trial/` are runnable positive examples; `neg/` checks that invalid code is rejected.

## Why this shape

Each directory has its own `package.blood`, so checks run in that package context rather than through a root package.

## Shape

- `blood-demo/package.blood` and `trial/package.blood` declare runnable entry points (`blood-demo/package.blood:1-5`, `trial/package.blood:1-5`).
- `neg/package.blood` is a check-only package (`neg/package.blood:1-4`).
- `verify.sh` checks/tests `blood-demo`, `trial`, and `hostos`, then runs the demo (`verify.sh:14-19`).
- `neg/run-negative.sh` creates and checks temporary cases; all except `d2` are expected to fail (`neg/run-negative.sh:1-20`).

## Connected to

- **owns:** the minimal example, trial programs, and compiler-rejection fixtures.
- **owned-by:** their package manifests and `.blood` sources.
- **joins:** `.blood/` toolchain and `scripts/blood-env.sh`.
- **looks-like-but-is-not:** `hostos/`, the primary OS implementation.

## If you change this

- **Hits:** package-specific manifests, `verify.sh`, and `neg/run-negative.sh` when changing `neg/`.
- **Does not hit:** the bare-metal linker/boot sequence.

## Surfaces

| Surface | Role |
|---|---|
| `verify.sh` | Checks and tests positive packages |
| `neg/run-negative.sh` | Runs negative compiler cases |
| `blood-demo/AGENTS.md` | Blood-specific edit guidance |

## See

- Source: `blood-demo/package.blood`, `trial/package.blood`, `neg/package.blood`, `verify.sh`, `neg/run-negative.sh`, `blood-demo/AGENTS.md`
- Process: [verify-project](../../processes/verify-project.md), [negative-cases](../../processes/negative-cases.md)
