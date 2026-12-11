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
  - uses: SebastienDegodez/microcks-agentic-toolkit/.github/workflows/shared/microcks-agent.md@9ff6b895b96f22fce855d3c7c331abb0e3b9ce5e
    with:
      toolkit-ref: 9ff6b895b96f22fce855d3c7c331abb0e3b9ce5e
---

# Improve the API examples

Follow the instructions of the shared agent.
