---
# Level 2: the agent every contracts repository inherits from the toolkit. Recompile after moving the pin:
# gh aw compile ai-examples
on:
  # A person puts the label on the pull request of an API: the agent improves that pull request, then the label is
  # removed so that it can be put again. Started by hand without a pull request number, it improves every API.
  label_command:
    name: ai-examples
    events: [pull_request]

permissions:
  contents: read
  pull-requests: read

engine: copilot

imports:
  - uses: SebastienDegodez/microcks-agentic-toolkit/.github/workflows/shared/microcks-agent.md@164699d871b8c55a06a99d009ff30c999dc81ac4
    with:
      toolkit-ref: 164699d871b8c55a06a99d009ff30c999dc81ac4
---

# AI examples

Follow the instructions of the shared agent.
