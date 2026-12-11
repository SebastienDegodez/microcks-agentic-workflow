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
  - uses: SebastienDegodez/microcks-agentic-toolkit/.github/workflows/shared/microcks-agent.md@907e584289f547b06ed747152e997989bc3acb31
    with:
      toolkit-ref: 907e584289f547b06ed747152e997989bc3acb31
---

# Improve the API examples

Follow the instructions of the shared agent.
