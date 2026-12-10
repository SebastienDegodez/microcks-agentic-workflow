---
# Copy into .github/workflows/ of a contracts repository on github.com, then run `gh aw compile`.
on:
  schedule: weekly on monday
  workflow_dispatch:

permissions:
  contents: read
  pull-requests: read

engine:
  id: copilot
  # The Copilot endpoint of the GHE.com tenant: the only line that differs from github.com.
  api-target: copilot-api.acme.ghe.com

imports:
  - uses: SebastienDegodez/microcks-agentic-workflow/.github/workflows/shared/microcks-agent.md@main
    with:
      toolkit-ref: main
---

# Improve the API examples

Follow the instructions of the shared agent.
