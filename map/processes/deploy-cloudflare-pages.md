---
type: process
status: stub
consumes: []
produces: []
description: Run project checks, then deploy only the landing page to Cloudflare Pages.
---

# Deploy Cloudflare Pages

The GitHub workflow gates a static production deployment on repository checks; the first deployment is pending Cloudflare configuration.

## Input → Movement → Output

The input is `index.html` and the checked-out project. GitHub Actions runs project and negative compiler checks, stages only the page, then Wrangler deploys the `main` branch to an existing Pages project (`.github/workflows/deploy-cloudflare-pages.yml:17-70`).

## Why this shape

Staging only the landing page prevents repository source, toolchain files, and local release artifacts from being uploaded to the public site (`.github/workflows/deploy-cloudflare-pages.yml:43-47`).

## Steps

1. On pull requests and pushes to `main`, run `./verify.sh` and `./neg/run-negative.sh` (`.github/workflows/deploy-cloudflare-pages.yml:3-8`, `25-29`).
2. After checks, deploy only on a push or manual dispatch from `main` (`.github/workflows/deploy-cloudflare-pages.yml:31-47`).
3. Require the Cloudflare token, account ID, and existing Pages project name (`.github/workflows/deploy-cloudflare-pages.yml:49-60`).
4. Run `wrangler pages deploy dist` for the production `main` branch (`.github/workflows/deploy-cloudflare-pages.yml:62-70`).

## If you change this

- **Hits:** `index.html`, this workflow, and the Cloudflare setup instructions in `documentation.md`.
- **Does not hit:** GitHub release asset publishing; this workflow does not upload APK or PWA archives.

## Surfaces

| Surface | Role |
|---|---|
| GitHub Actions | Runs checks and deployment |
| Cloudflare Pages | Hosts the static landing page |
| Repository settings | Supplies the project variable and Cloudflare secrets |

## See

- Objects: [Toolchain and scripts](../objects/tooling/toolchain-and-scripts.md)
- Source: `.github/workflows/deploy-cloudflare-pages.yml`, `index.html`, `documentation.md`
