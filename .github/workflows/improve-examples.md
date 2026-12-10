---
# This repository inherits its agent exactly as any other repository would, from the one shared file.
on:
  schedule: weekly on monday
  workflow_dispatch:

permissions:
  contents: read
  pull-requests: read

engine: copilot

imports:
  - shared/microcks-agent.md
---

# Improve the API examples

Follow the instructions of the shared agent.
