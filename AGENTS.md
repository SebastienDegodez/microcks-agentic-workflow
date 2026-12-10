# Agents guide

What this repository is and how it is laid out is in [README.md](README.md). This page holds what an agent needs to
change it safely.

## Layout

| Path | Holds | Rule |
| --- | --- | --- |
| `apis/<api>/openapi.yaml` | The contract | Never changed by the level 2 agent. |
| `apis/<api>/*.yaml` | APIExamples and APIMetadata | A person's file is never rewritten; level 1 writes only `foundry.examples.yaml`, the agent only `ai.examples.yaml`. |
| `.foundry/config.yaml` | Seed of level 1 | Same contract + same seed = same proposals. |
| `scripts/` | Level 1 (`level1.sh`, `manifest.py`, `level1-branches.sh`), the checks in order (`check-branches.sh`: `lint.sh` + `lint.py`, then `microcks-check.sh`), the pull requests (`open-level1-prs.sh`), the agent's gate (`judge-agent-output.sh`) | Bash + Python 3 with PyYAML and jsonschema; Spectral and the Microcks ruleset pinned in `scripts/lint/package.json`, installed by `lint.sh` on first use. They run the same in CI and locally. |
| `schemas/` | Microcks APIExamples and APIMetadata v1alpha1 schemas | Copied from Microcks; `lint.py` drops their `#…` `$id` values before validating. |
| `.github/actions/` | Composite actions wrapping the scripts | Host-agnostic: sources are fetched anonymously from github.com. |
| `.github/workflows/shared/microcks-agent.md` | The one agent every repository inherits | Must name no host. The engine stays in the importing workflow. |
| `examples/consumer/` | What a repository copies, per host | The two files differ only by the `engine` block (an acceptance scenario checks it). |
| `features/` | Acceptance scenarios (Cucumber, French) | Written before the code. |

## Working rules

- Acceptance first: add or change a scenario in `features/`, see it fail, then change the code.
- After editing an agentic workflow `.md`, run `gh aw compile` and commit the `.lock.yml`. Compile with a GitHub
  token so that gh-aw pins its actions to full SHAs.
- gh-aw pitfalls met so far:
  - a shared file cannot set `engine`; the importing workflow always gives it;
  - `services:` with published ports need the `docker-sudo-iptables` sandbox, so Microcks is started by a trusted
    step instead, outside the agent's sandbox;
  - the safe-outputs job runs even when the agent job fails, so the Microcks gate lives in
    `safe-outputs.threat-detection.post-steps`: a failing detection job stops the pull requests.
- Microcks pitfalls: a mock path writes spaces as `+`; a test run on a Microcks that just started can play no
  request, so the judge runs it again while the repository holds examples; a re-import keeps examples of the previous
  import, so the judge deletes the service first and judges one API per branch.
- Checks run before a pull request exists, in order: lint, then Microcks only if the lint passes. A level 1 branch
  that fails the lint gets no pull request; one Microcks rejects gets `needs-values`. The agent's branches get no
  pull request on either failure.
- `scripts/lint/spectral.yaml` extends the Microcks ruleset first: it turns `spectral:oas` off, so `spectral:oas` comes
  after it. Errors fail the lint; warnings (missing Microcks conventions, such as inline examples) are only reported.
  `oas3-valid-media-example` is off: the Pastry contract gives XML examples as strings.
- Level 1 leaves a required string or boolean out when no example or dictionary resolves it (an API Foundry rule):
  Microcks then rejects the proposal, and its pull request is labelled `needs-values` instead of being dropped.
