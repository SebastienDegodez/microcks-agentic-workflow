---
# Copy into .github/workflows/ of a contracts repository, then run `gh aw compile`.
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

# The toolkit is mirrored in the enterprise (here acme/microcks-agentic-workflow), with the same shared agent.
imports:
  - uses: acme/microcks-agentic-workflow/.github/workflows/shared/microcks-agent.md@598eff8d9b56dc423894fbcea8e4005f55c0be8d
    with:
      toolkit-repository: https://acme.ghe.com/acme/microcks-agentic-workflow
      toolkit-ref: 598eff8d9b56dc423894fbcea8e4005f55c0be8d
---

# Improve the API examples

Follow the instructions of the shared agent.
