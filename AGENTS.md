# Agents guide

What this repository is and how it is laid out is in [README.md](README.md). This page holds what an agent needs to
change it safely.

## Layout

| Path | Holds | Rule |
| --- | --- | --- |
| `apis/<api>/openapi.yaml` | The contract | Never changed by the level 2 agent. |
| `apis/<api>/*.yaml` | APIExamples and APIMetadata | A person's file is never rewritten; level 1 writes only `foundry.examples.yaml`, the agent only `ai.examples.yaml`. |
| `.foundry/config.yaml` | Seed of level 1 | Same contract + same seed = same proposals. |
| `scripts/` | Level 1 (`build-foundry.sh`, `level1.sh`, `manifest.py`, `level1-branches.sh`), the checks in order (`checks.sh` = `lint.sh` + `lint.py`, then `microcks-check.sh`; `check-branches.sh` per level 1 branch; `start-microcks.sh`), the pull requests (`open-level1-prs.sh` + `forge/<forge>.sh`), all of level 1 (`propose.sh`), the agent's gate (`judge-agent-output.sh`) | The only logic: every CI and the local skill call these, never their own copy. Bash + Python 3 with PyYAML and jsonschema; Spectral and the Microcks ruleset pinned in `scripts/lint/package.json`. They speak to the CI through `lib/ci.sh` (GitHub, Azure Pipelines or a terminal). |
| `schemas/` | Microcks APIExamples and APIMetadata v1alpha1 schemas | Copied from Microcks; `lint.py` drops their `#…` `$id` values before validating. |
| `prompts/improve-examples-rules.md` | The rules of the level 2 agent | Shared by the gh-aw agent and the local skill: platform-neutral, no CI path, no tool name. |
| `.github/actions/`, `.github/workflows/checks.yml`, `level-1.yml` | GitHub wrappers: composite actions and reusable workflows (`workflow_call`) | Thin: set up the runner, call `scripts/`. A caller gives `toolkit-repository` (its mirror on GHE.com) and `toolkit-ref`. |
| `azure-pipelines/` | Azure Pipelines job templates, extended by a contracts repository | Thin, like the GitHub wrappers; checkouts land in `$(Agent.BuildDirectory)/contracts` and `/toolkit`. Validate against the Azure Pipelines schema (`service-schema.json` of microsoft/azure-pipelines-vscode): it wants booleans quoted. |
| `.github/workflows/shared/microcks-agent.md` | The one agent every repository inherits | Must name no host. The engine stays in the importing workflow. |
| `.agents/skills/improve-api-examples/` | Level 2 on a laptop (Copilot CLI reads `.agents/skills`, Claude Code `.claude/skills`, a symlink) | Same rules file, same checks; commits nothing unless asked. |
| `examples/consumer/` | What a contracts repository copies, per host | github.com and GHE.com differ only by the `engine` and `imports` blocks (an acceptance scenario checks it). |
| `docs/brancher.md` | The setup guide for people | French; settings and secrets live there, not in the README. |
| `features/` | Acceptance scenarios (Cucumber, French) | Written before the code. |

## Working rules

- Acceptance first: add or change a scenario in `features/`, see it fail, then change the code.
- Every `uses:` names a full commit SHA, with the tag in a comment (`@<sha> # v7.0.1`): actions, reusable workflows,
  gh-aw imports, the examples to copy. `scripts/check-pinned-actions.sh` fails CI otherwise. Find a SHA with
  `git ls-remote --tags https://github.com/<owner>/<repo>` (an annotated tag: take its `^{}` line).
- After editing an agentic workflow `.md`, run `gh aw compile` and commit the `.lock.yml`. gh-aw pins its own actions
  from `.github/aw/actions-lock.json`; add an entry there when gh-aw moves to a new version.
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
- Microcks picks a mock among responses with the same dispatch criteria at random, then narrows by Accept: level 1
  adds `Accept` to the examples of an operation with several media types (`scripts/accept-headers.py`), otherwise
  Pastry's `nominal` gets the XML `Eclair Cafe Xml` about one run in two.
- Level 1 leaves a required string or boolean out when no example or dictionary resolves it (an API Foundry rule):
  Microcks then rejects the proposal, and its pull request is labelled `needs-values` instead of being dropped.
