#!/usr/bin/env bash
# Pushes each branch level1-branches.sh prepared and opens its pull request, one per API, as a draft labelled
# `examples`. A branch whose pull request is already open is updated in place. Microcks judges each branch first and its
# verdict goes in the description: level 1 invents no value for a required field it cannot resolve (no example, no
# dictionary entry), so Microcks may reject its proposal; that pull request is labelled `needs-values`, for a person,
# a team dictionary or the level 2 agent to complete.
#
#   open-level1-prs.sh <repository> <level 1 output>
#
# Needs   GH_TOKEN (contents and pull requests: write), GITHUB_REPOSITORY, MICROCKS_URL, the gh command line.
set -euo pipefail

repository=$(cd "$1" && pwd)
output=$(cd "$2" && pwd)
here=$(cd "$(dirname "$0")" && pwd)
base=$(git -C "$repository" rev-parse --abbrev-ref HEAD)
owner=${GITHUB_REPOSITORY%%/*}

while read -r api branch; do
  [ -n "$api" ] || continue
  worktree=$(mktemp -d)
  git -C "$repository" worktree add -q --detach "$worktree" "$branch"
  verdict=passed
  labels=(examples)
  if ! bash "$here/microcks-check.sh" "$worktree" "$output/$api/judgement" "$api" > /dev/null; then
    verdict=rejected
    labels+=(needs-values)
    echo "::warning title=Microcks rejects the level 1 proposal for ${api}::the pull request is labelled needs-values"
  fi
  git -C "$repository" push -q --force origin "$branch"
  open=$(gh api "repos/$GITHUB_REPOSITORY/pulls?state=open&head=$owner:$branch" --jq 'length')
  if [ "$open" != "0" ]; then
    echo "$api: pull request already open, branch updated"
    continue
  fi
  body=$(cat <<BODY
Level 1 proposes deterministic examples for \`$api\`, drawn by \`foundry generate\` (API Foundry) from the contract and the
seed of \`.foundry/config.yaml\`.

**Microcks: $verdict.** $(if [ "$verdict" = passed ]; then echo "Imported with the other examples of the API, no contradiction with the contract."; else echo "Level 1 invents no value it cannot resolve; complete these examples before merging:"; fi)

$(if [ "$verdict" = rejected ]; then jq -r '.apis[] | .failures[] | "- `\(.operation // "import")` \(.example // ""): \(.message | gsub("\n"; "; "))"' "$output/$api/judgement/judgement.json"; fi)

| Operation | Gaps before |
| --- | --- |
$(jq -r --arg api "$api" '.apis[] | select(.name == $api) | .operations[] | "| `\(.key)` | \(if (.gaps | length) == 0 then "none" else (.gaps | join(", ")) end) |"' "$output/manifest.json")

Coverage report:

\`\`\`
$(cat "$output/$api/report.txt")
\`\`\`

The level 2 agent may refine these examples later in \`ai.examples.yaml\`.
BODY
)
  number=$(gh api "repos/$GITHUB_REPOSITORY/pulls" -f title="[examples] $api: level 1 proposals" -f head="$branch" \
      -f base="$base" -f body="$body" -F draft=true --jq .number)
  label_args=()
  for label in "${labels[@]}"; do label_args+=(-f "labels[]=$label"); done
  gh api "repos/$GITHUB_REPOSITORY/issues/$number/labels" "${label_args[@]}" > /dev/null || true
  echo "$api: pull request #$number opened"
done < "$output/branches.txt"
