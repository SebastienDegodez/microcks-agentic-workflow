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
  - uses: SebastienDegodez/microcks-agentic-toolkit/.github/workflows/shared/microcks-agent.md@104fd193cdcf92a3907cbd674cea30a7ded948a9
    with:
      toolkit-ref: 104fd193cdcf92a3907cbd674cea30a7ded948a9
---

# Improve the API examples

Follow the instructions of the shared agent.
