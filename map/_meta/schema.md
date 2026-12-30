# BloodOS system-map schema

Cards are a navigational index over the live repository, not a second specification. Keep one card per cohesive source concept and cite the implementation that owns the fact.

## Node types

| `type:` | Lives at | Carries |
|---|---|---|
| `object` | `objects/<cluster>/<slug>.md` | Source, shape, relationships, first-order Hits / Does not hit |
| `process` | `processes/<slug>.md` | Real command flow, inputs, outputs, steps, and first-order effects |

## Status and universe

- `universe: live`: currently in force; implementation is the source of truth.
- `universe: leftover`: present but not on the main path; touch only when that path is in scope.
- `universe: ghost`: named or filed but not wired; do not implement against it.
- `status: verified` requires `checked` and `revision` plus citations to current source.
- Use `status: stale` when a source changed after the cited revision, and `status: stub` only for an intentionally incomplete card.

## Naming and citations

Use kebab-case filenames and `cluster` values matching the containing folder. `entity` names the owning source path. Cite source as `path:line`; when claims depend on multiple files, list each source in `See`. Update citations and the generated index when a source changes.

The `_templates/` starters and `_tools/` scripts are copied from `.github/skills/icm-architect/`; their MIT license and copyright notice are in `.github/skills/icm-architect/LICENSE`.
