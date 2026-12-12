---
# Level 2: the agent every contracts repository inherits from the toolkit. Recompile after moving the pin:
# gh aw compile improve-examples
on:
  # Started by the deterministic examples once they succeed (their weekly run included), or by hand.
  workflow_dispatch:

permissions:
  contents: read
  pull-requests: read

engine: copilot

imports:
  - uses: SebastienDegodez/microcks-agentic-toolkit/.github/workflows/shared/microcks-agent.md@1ed36b44b52146c7d559618bf03f33002aa6e597
    with:
      toolkit-ref: 1ed36b44b52146c7d559618bf03f33002aa6e597
---

# AI examples

Follow the instructions of the shared agent.
