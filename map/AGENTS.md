# BloodOS System Map

This map describes the repository without replacing its source files. Source code and scripts remain the source of truth; cards cite them.

## Where things live

| Path | Holds |
|---|---|
| `CONTEXT.md` | Inventory scope, status vocabulary, and repository facts |
| `objects/` | Source nouns grouped by editor task |
| `processes/` | Verified build, test, run, and install flows |
| `effects/CONTEXT.md` | First-order change-impact routing |
| `_meta/schema.md` | Card fields and status rules |
| `_templates/` | ICM object and process card starters |
| `_tools/` | ICM link checker and generated-index tool |

## Route by change

| If changing | Open |
|---|---|
| Hosted OS implementation | `objects/runtime/hosted-os.md`, then `processes/run-hostos.md` and `processes/verify-project.md` |
| Language examples or compiler-rejection cases | `objects/examples/blood-packages.md`, then `processes/verify-project.md` |
| Bare-metal demo | `objects/runtime/bare-metal-demo.md`, then `processes/build-bare.md` |
| Toolchain setup or shell paths | `objects/tooling/toolchain-and-scripts.md`, then the relevant process card |
| Release instructions | `CONTEXT.md` and the release section in `documentation.md` |
| Website or Cloudflare deployment | `index.html` and `processes/deploy-cloudflare-worker.md` |

Indexes are generated from card frontmatter. Verify source claims against the cited file before editing; update card citations and regenerate the affected index after source changes.
