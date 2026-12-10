---
# Copy into .github/workflows/ of a contracts repository, then run `gh aw compile`.
on:
  schedule: weekly on monday
  workflow_dispatch:

permissions:
  contents: read
  pull-requests: read

engine: copilot

imports:
  - uses: SebastienDegodez/microcks-agentic-workflow/.github/workflows/shared/microcks-agent.md@598eff8d9b56dc423894fbcea8e4005f55c0be8d
    with:
      toolkit-ref: 598eff8d9b56dc423894fbcea8e4005f55c0be8d
---

# Improve the API examples

Follow the instructions of the shared agent.
