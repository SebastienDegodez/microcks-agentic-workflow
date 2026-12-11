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
  - uses: SebastienDegodez/microcks-agentic-toolkit/.github/workflows/shared/microcks-agent.md@fc42506c21e2309ce149a885780f4668d7c9edb9
    with:
      toolkit-ref: fc42506c21e2309ce149a885780f4668d7c9edb9
---

# Improve the API examples

Follow the instructions of the shared agent.
