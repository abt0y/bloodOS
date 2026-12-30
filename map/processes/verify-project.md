---
type: process
status: verified
checked: 2026-12-30
revision: f189ace0beaff8a7c87f0e03357d704b48f9b594
consumes: []
produces: []
description: Check and test positive Blood packages and run the Blood demo.
---

# Verify project

`./verify.sh` checks and tests `blood-demo`, `trial`, and `hostos`, runs hostos tests in the VM engine, and runs the demo (`verify.sh:1-21`).

## Input → Movement → Output

The inputs are the three positive package directories and the local toolchain. The script runs their checks/tests and an additional VM test, then reports pass/fail.

## Why this shape

`neg/` is deliberately separate: its cases assert compiler rejection and are run by `neg/run-negative.sh`, not by `verify.sh`.

## Steps

1. Load `scripts/blood-env.sh` (`verify.sh:3-4`).
2. Check and test each positive package (`verify.sh:14-17`).
3. Run the hostos VM test and `blood-demo` (`verify.sh:18-19`).
4. Return nonzero if any step failed (`verify.sh:20-21`).

## If you change this

- **Hits:** positive package manifests, test entry points, and the script's package list.
- **Does not hit:** negative cases or bare-metal boot unless explicitly added to this flow.

## Surfaces

| Surface | Role |
|---|---|
| `verify.sh` | Main verification command |
| Developer / CI consumer | Reads per-step PASS/FAIL output |

## See

- Objects: [Blood example and validation packages](../objects/examples/blood-packages.md), [Hosted OS](../objects/runtime/hosted-os.md)
- Source: `verify.sh`
