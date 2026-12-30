---
type: process
status: stub
consumes: []
produces: []
description: Run project checks, then deploy only the landing page as Worker Static Assets.
---

# Deploy Cloudflare Worker

The GitHub workflow gates a static production deployment on repository checks; the first deployment has not yet been observed.

## Input → Movement → Output

The input is `index.html` and the checked-out project. GitHub Actions runs project and negative compiler checks, stages only the page, then Wrangler deploys it to the existing `mainpagegiong` Worker (`.github/workflows/deploy-cloudflare-worker.yml:17-70`).

## Why this shape

Staging only the landing page prevents repository source, toolchain files, and local release artifacts from being uploaded to the public site (`.github/workflows/deploy-cloudflare-worker.yml:43-47`).

## Steps

1. On pull requests and pushes to `main`, run `./verify.sh` and `./neg/run-negative.sh` (`.github/workflows/deploy-cloudflare-worker.yml:3-8`, `25-29`).
2. After checks, deploy only on a push or manual dispatch from `main` (`.github/workflows/deploy-cloudflare-worker.yml:31-47`).
3. Require the Cloudflare token, account ID, and Worker name (`.github/workflows/deploy-cloudflare-worker.yml:49-60`).
4. Run `wrangler deploy --name=...`; `wrangler.toml` defines the Static Assets directory and compatibility date (`.github/workflows/deploy-cloudflare-worker.yml:62-70`, `wrangler.toml`).
5. If Wrangler reports `No access to the specified service`, check the token's **Edit Cloudflare Workers** permission, account scope, and that the Worker belongs to the account in `CLOUDFLARE_ACCOUNT_ID` (`documentation.md`).

## If you change this

- **Hits:** `index.html`, this workflow, and the Cloudflare setup instructions in `documentation.md`.
- **Does not hit:** GitHub release asset publishing; this workflow does not upload APK or PWA archives.

## Surfaces

| Surface | Role |
|---|---|
| GitHub Actions | Runs checks and deployment |
| Cloudflare Worker | Hosts the static landing page |
| Repository settings | Supplies the project variable and Cloudflare secrets |

## See

- Objects: [Toolchain and scripts](../objects/tooling/toolchain-and-scripts.md)
- Source: `.github/workflows/deploy-cloudflare-worker.yml`, `wrangler.toml`, `index.html`, `documentation.md`
