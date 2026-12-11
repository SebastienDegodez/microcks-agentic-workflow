---
# Level 2: the agent every contracts repository inherits from the toolkit. Recompile after moving the pin:
# gh aw compile improve-examples
on:
  schedule: weekly on monday
  workflow_dispatch:

permissions:
  contents: read
  pull-requests: read

engine: copilot

imports:
  - uses: SebastienDegodez/microcks-agentic-toolkit/.github/workflows/shared/microcks-agent.md@8d31bcc8fbbf267eabac09cff745313f661666f2
    with:
      toolkit-ref: 8d31bcc8fbbf267eabac09cff745313f661666f2
---

# Improve the API examples

Follow the instructions of the shared agent.
