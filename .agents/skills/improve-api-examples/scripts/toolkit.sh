#!/usr/bin/env bash
# Prints the path of the microcks-agentic-workflow toolkit for the contracts repository in the current directory:
# the repository itself when it is the toolkit, otherwise a copy fetched into .github/.toolkit/, ignored by git.
#
# Reads   TOOLKIT_URL (default https://github.com/sebastiendegodez/microcks-agentic-workflow), TOOLKIT_REF (default main).
set -euo pipefail

if [ -e scripts/level1.sh ] && [ -e prompts/improve-examples-rules.md ]; then
  pwd
  exit 0
fi
url=${TOOLKIT_URL:-https://github.com/sebastiendegodez/microcks-agentic-workflow}
ref=${TOOLKIT_REF:-main}
into=.github/.toolkit
if [ ! -e "$into/scripts/level1.sh" ] || [ "$(git -C "$into" rev-parse FETCH_HEAD 2>/dev/null)" != "$(git ls-remote "$url" "$ref" | cut -f1)" ]; then
  rm -rf "$into"
  git init -q "$into"
  git -C "$into" fetch -q --depth 1 "$url" "$ref"
  git -C "$into" checkout -q FETCH_HEAD
  grep -qx '.github/.toolkit/' .git/info/exclude 2>/dev/null || echo '.github/.toolkit/' >> .git/info/exclude
fi
cd "$into" && pwd
