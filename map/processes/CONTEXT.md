# BloodOS processes

Only documented, executable repository flows are listed here.

| Process | Input → output |
|---|---|
| [Run hosted OS](run-hostos.md) | package → `hostos.bin` → shell |
| [Verify project](verify-project.md) | positive packages → checks/tests |
| [Negative cases](negative-cases.md) | temporary invalid source → rejection results |
| [Build bare demo](build-bare.md) | Blood + assembly/C → QEMU image |
| [Install Blood toolchain](install-blood-toolchain.md) | verified upstream release → user toolchain root |
| [Deploy Cloudflare Worker](deploy-cloudflare-worker.md) | verified source → Static Assets Worker deployment (pending Cloudflare setup) |
