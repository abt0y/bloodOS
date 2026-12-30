# BloodOS

BloodOS is a teaching-scale Blood project; its source directories and shell scripts are canonical.

## Where things live

| Path | Holds |
|---|---|
| `hostos/` | Hosted OS package |
| `blood-demo/`, `trial/`, `neg/`, `bare/` | Language examples and validation packages |
| `scripts/`, `run.sh`, `verify.sh`, `doctor.sh` | Toolchain environment and project commands |
| `map/AGENTS.md` | Cited repository map and change-impact routing |
| `README.md`, `documentation.md` | User setup and release information |

## Route by task

| Task | Start at |
|---|---|
| Change-impact or repository layout | [map/AGENTS.md](map/AGENTS.md) |
| Edit Blood code | `docs/skill/SKILL.md`; read `blood-demo/AGENTS.md` when editing `blood-demo/` |
| Edit the landing page or deployment | `index.html`, then [map/processes/deploy-cloudflare-worker.md](map/processes/deploy-cloudflare-worker.md) |
| Run project checks | `./verify.sh` |
| Run the hosted OS | `./run.sh` |

Keep package paths stable unless a separately approved migration updates every referrer.
