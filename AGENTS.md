# Agents guide

This is a demo contracts repository: it holds contracts and examples only. All logic (scripts, reusable workflows,
the shared agent, the rules, the tests) lives in SebastienDegodez/microcks-agentic-toolkit; change it there.

## Layout

| Path | Holds | Rule |
| --- | --- | --- |
| `apis/<api>/openapi.yaml` | The contract | Never changed by the level 2 agent. |
| `apis/<api>/<api>.examples.yaml` | The API's one examples file | Level 1 adds the examples it lacks without changing any; the agent improves it in place (and may write `<api>.metadata.yaml` for a dispatcher). Other files are never written. |
| `.foundry/config.yaml` | Seed of level 1 | Same contract + same seed = same proposals. |
| `.github/workflows/level-1.yml`, `checks.yml` | Callers of the toolkit's reusable workflows | Copies of the toolkit's `examples/consumer/github.com/`. |
| `.github/workflows/improve-examples.md` | The level 2 agent, imported from the toolkit's `shared/microcks-agent.md` | Recompile with `gh aw compile improve-examples` and commit the `.lock.yml`; `.github/aw/imports/` is gh-aw's cache of the import, `.github/aw/actions-lock.json` pins gh-aw's actions. |

## Working rules

- The toolkit is pinned by one full commit SHA, written in every `uses:`, `toolkit-ref:` and the gh-aw import. To
  move it, replace the SHA everywhere, then recompile the agentic workflow.
- Every `uses:` names a full commit SHA, with the tag in a comment for third-party actions. Check with the toolkit's
  `scripts/check-pinned-actions.sh <this repository>`.
- `TOOLKIT_TOKEN` (a read-only token on the toolkit) is only needed while the toolkit is private.
