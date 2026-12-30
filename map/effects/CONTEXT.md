# Change-impact index

Open the owning object card first. These are first-order effects only; follow that card's `See` links for adjacent files.

| Change | Open these cards |
|---|---|
| `hostos/` package or shell behavior | [Hosted OS](../objects/runtime/hosted-os.md), [Run hosted OS](../processes/run-hostos.md), [Verify project](../processes/verify-project.md) |
| `blood-demo/`, `trial/`, or `neg/` | [Blood example and validation packages](../objects/examples/blood-packages.md), [Verify project](../processes/verify-project.md), [Negative cases](../processes/negative-cases.md) |
| `bare/` or QEMU boot path | [Bare-metal demo](../objects/runtime/bare-metal-demo.md), [Build bare demo](../processes/build-bare.md) |
| `.blood/`, compiler selection, or script paths | [Toolchain and scripts](../objects/tooling/toolchain-and-scripts.md), then the affected run/build process |
| Release assets or publication metadata | `documentation.md` release section; first confirm the publisher's tag, asset URLs, and checksums |
| `index.html`, `wrangler.toml`, or Cloudflare deployment | [Deploy Cloudflare Worker](../processes/deploy-cloudflare-worker.md); deployment publishes only the landing page |

This index only covers references inside the checkout. The owner reported no known external path consumers on `2026-12-30`; recheck before any physical source move.
