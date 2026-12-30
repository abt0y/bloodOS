---
type: process
status: verified
checked: 2026-12-30
revision: f189ace0beaff8a7c87f0e03357d704b48f9b594
consumes: []
produces: []
description: Generate temporary negative fixtures and verify compiler outcomes.
---

# Run negative cases

`neg/run-negative.sh` writes each fixture to `neg/case.blood`, invokes `blood check`, then removes the fixture (`neg/run-negative.sh:1-20`).

## Input → Movement → Output

The script contains source snippets as inputs, checks them using the `neg` package, and prints compiler results; case `d2` is intentionally valid while the other listed cases should reject.

## Why this shape

Fixtures are written on demand so the negative package does not retain generated cases.

## Steps

1. Change to `neg/` and load `../scripts/blood-env.sh` (`neg/run-negative.sh:3`).
2. Write each case, run `blood check .`, remove the file, and check the package again (`neg/run-negative.sh:4-20`).

## If you change this

- **Hits:** `neg/package.blood`, its base namespace, and this script's snippets.
- **Does not hit:** `verify.sh`, which does not invoke this script.

## Surfaces

| Surface | Role |
|---|---|
| `neg/run-negative.sh` | Manual compiler-rejection test |
| `neg/case.blood` | Temporary generated source |

## See

- Objects: [Blood example and validation packages](../objects/examples/blood-packages.md)
- Source: `neg/run-negative.sh`, `neg/package.blood`
