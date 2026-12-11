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
  - uses: SebastienDegodez/microcks-agentic-toolkit/.github/workflows/shared/microcks-agent.md@bd6842f481b74394b62bab3c946f53b49d441617
    with:
      toolkit-ref: bd6842f481b74394b62bab3c946f53b49d441617
---

# Improve the API examples

Follow the instructions of the shared agent.
