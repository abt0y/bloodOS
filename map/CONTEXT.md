# BloodOS repository map

One job: route an editor from a repository change to its canonical source and first-order effects. This map is an overlay; it does not move or duplicate implementation files.

## Scope and checked revision

- Inventory checked: `2026-12-30`, commit `f189ace0beaff8a7c87f0e03357d704b48f9b594`.
- `hostos/` is the hosted Blood OS; `bare/` is a separate freestanding/QEMU demo. `blood-demo/` and `trial/` are positive Blood packages; `neg/` contains compiler rejection cases.
- `.blood/` supplies the Blood toolchain; `scripts/` and root shell scripts select and invoke it.
- `README.md`, `documentation.md`, and `TESTING-REPORT.md` are tracked documentation. `docs/skill/` is Blood language reference material; `docs/README.md` is an unrelated Blood-language README whose links target files absent from this repository.
- `releases/` currently contains local, untracked `0.0.23` PWA/APK/source artifacts. No public `0.0.23` tag or release, publisher checksum file, PWA/Android source tree, app manifest in the tracked tree, or Gradle/package manifest was found. Treat release URL and publisher checksum as TBD.
- An untracked root `index.html` appeared after the initial inventory. It is a standalone landing page without a manifest or service-worker reference; it now contains release information, but its relationship to the release PWA remains unverified.
- `.github/workflows/deploy-cloudflare-worker.yml` and `wrangler.toml` are now present in the worktree. They gate a Static Assets Worker deployment on the project checks; the first Cloudflare deployment has not yet been observed.
- No external path consumers are known (owner-confirmed `2026-12-30`).

## Top-level inventory

| Area | ICM role | Last changed in Git |
|---|---|---|
| `README.md`, `documentation.md`, `TESTING-REPORT.md` | Catalog and user-facing documentation | `README.md`: `f189ace` (2026-12-30); `documentation.md`: `b892fe7` (2026-12-28) |
| `hostos/`, `bare/`, `blood-demo/`, `trial/`, `neg/` | Live source products; manifests define package boundaries | `hostos/`: `0578f5e` (2026-12-28); `bare/`: `236d9e5` (2026-12-28); remaining packages: `b892fe7` (2026-12-28) |
| `.blood/`, `scripts/`, `run.sh`, `verify.sh`, `doctor.sh` | Toolchain factory and executable process contracts | `scripts/`: `b892fe7` (2026-12-28) |
| `.github/` | Installed agent skill and current-worktree CI/deployment workflow | Current worktree; not in the baseline commit |
| `wrangler.toml` | Current-worktree Workers Static Assets configuration for `dist/` | Current worktree; not in the baseline commit |
| `docs/` | Legal/reference material; no source files are owned here | Latest relevant tracked change: `b892fe7` (2026-12-28) |
| `hostos.bin` | Generated product artifact, ignored for future changes but tracked in the current revision | `b892fe7` (2026-12-28) |
| `releases/` | Local-only release products, untracked; not a canonical source location | Not in Git history |
| `index.html` | Landing page; outside the verified release/package flows | Not in baseline Git history |

No area was classified as dead: apparent duplicates and release products are retained, and the ICM map does not move or delete subject files.

## How to use this map

Read [the object index](objects/CONTEXT.md) for what owns a behavior, then [the process index](processes/CONTEXT.md) for how it runs. For a change, follow [the impact index](effects/CONTEXT.md). The source file named by a card wins if the card and implementation disagree.

## Validation

From the repository root, run `python -I map/_tools/links.py map` to check map links. Regenerate indexes with `python -I map/_tools/index.py map/objects/runtime map/objects/examples map/objects/tooling map/processes`; do not edit generated `_index.md` files by hand.
