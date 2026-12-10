#!/usr/bin/env bash
# Level 1: proposes deterministic APIExamples for every API of a contracts repository, with the `foundry generate`
# command line of API Foundry, then writes the manifest of the components it found for the level 2 agent.
#
#   level1.sh <repository> <output directory>
#
# Reads   <repository>/apis/<api>/openapi.yaml, <repository>/.foundry/ (seed, dictionaries)
# Writes  <output>/<api>/examples.yaml, <output>/<api>/report.txt, <output>/manifest.json, <output>/summary.md
# Exits   1 when a contract could not be read or a proposal failed its checks; the other APIs are still proposed.
set -euo pipefail

repository=$(cd "$1" && pwd)
mkdir -p "$2"
output=$(cd "$2" && pwd)
foundry=${FOUNDRY_BIN:-foundry}
here=$(cd "$(dirname "$0")" && pwd)
. "$here/lib/ci.sh"

# foundry names the team space after its folder, which must be a slug: run in a work folder named after the team.
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
team="$work/contracts"
mkdir -p "$team"
cp -R "$repository/.foundry" "$team/.foundry"

failures="$output/failures.tsv"
: > "$failures"
for contract in "$repository"/apis/*/openapi.yaml; do
  [ -e "$contract" ] || continue
  api=$(basename "$(dirname "$contract")")
  rm -rf "${output:?}/$api" "$work/out"
  mkdir -p "$output/$api"
  if "$foundry" generate --contract "$contract" --team-space "$team" --output-directory "$work/out" --lang en \
      > "$output/$api/report.txt" 2>&1; then
    find "$work/out" -name '*.examples.yaml' -exec mv {} "$output/$api/examples.yaml" \;
    python3 "$here/accept-headers.py" "$contract" "$output/$api/examples.yaml"
  else
    printf '%s\t%s\n' "$api" "$(tail -n 1 "$output/$api/report.txt")" >> "$failures"
  fi
done

python3 "$here/manifest.py" "$repository" "$output"

ci_summary "$output/summary.md"
if [ -s "$failures" ]; then
  while IFS=$'\t' read -r api reason; do ci_error "Level 1 refused $api" "$reason"; done < "$failures"
  exit 1
fi
