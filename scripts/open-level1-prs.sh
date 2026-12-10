#!/usr/bin/env bash
# The last step, once check-branches.sh has run the checks of each branch: pushes the branch and opens its pull
# request, one per API, as a draft labelled `examples`, the result of every check in its description. A branch whose
# lint failed is not proposed: its files are malformed. A branch Microcks rejects is proposed with the label
# `needs-values`: level 1 invents no value for a required field it cannot resolve (no example, no dictionary entry), so
# a person, a team dictionary or the level 2 agent completes it. A pull request already open is updated in place.
#
#   open-level1-prs.sh <repository> <level 1 output>
#
# Needs   GH_TOKEN (contents and pull requests: write), GITHUB_REPOSITORY, the gh command line.
set -euo pipefail

repository=$(cd "$1" && pwd)
output=$(cd "$2" && pwd)
base=$(git -C "$repository" rev-parse --abbrev-ref HEAD)
owner=${GITHUB_REPOSITORY%%/*}
failed=0

while read -r api branch; do
  [ -n "$api" ] || continue
  lint=$(jq -r .lint "$output/$api/checks.json")
  microcks=$(jq -r .microcks "$output/$api/checks.json")
  if [ "$lint" != passed ]; then
    echo "::error title=Lint refuses the level 1 proposal for ${api}::no pull request opened"
    continue
  fi
  verdict=passed
  labels=(examples)
  if [ "$microcks" != passed ]; then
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

Checks run before this pull request, in order:

1. **Lint: passed.** Spectral on the contract, the Microcks v1alpha1 schema on every examples and metadata file.
2. **Microcks: $verdict.** $(if [ "$verdict" = passed ]; then echo "Imported with the other examples of the API, no contradiction with the contract."; else echo "Level 1 invents no value it cannot resolve; complete these examples before merging:"; fi)

$(if [ "$verdict" = rejected ]; then jq -r '.apis[] | .failures[] | "- `\(.operation // "import")` \(.example // ""): \(.message | gsub("\n"; "; "))"' "$output/$api/judgement/judgement.json"; fi)

| Operation | Gaps before |
| --- | --- |
$(jq -r --arg api "$api" '.apis[] | select(.name == $api) | .operations[] | "| `\(.key)` | \(if (.gaps | length) == 0 then "none" else (.gaps | join(", ")) end) |"' "$output/manifest.json")

Coverage report:

\`\`\`
$(grep -v '^Written: ' "$output/$api/report.txt")
\`\`\`

The level 2 agent may refine these examples later in \`ai.examples.yaml\`.
BODY
)
  if ! number=$(gh api "repos/$GITHUB_REPOSITORY/pulls" -f title="[examples] $api: level 1 proposals" -f head="$branch" \
      -f base="$base" -f body="$body" -F draft=true --jq .number 2> "$output/$api/create.err"); then
    cat "$output/$api/create.err" >&2
    hint="see the log above"
    grep -q 'not permitted to create' "$output/$api/create.err" \
      && hint="enable Settings > Actions > General > Allow GitHub Actions to create and approve pull requests"
    echo "::error title=No pull request for ${api}::branch $branch is pushed, but GitHub refused the pull request: $hint"
    failed=1
    continue
  fi
  label_args=()
  for label in "${labels[@]}"; do label_args+=(-f "labels[]=$label"); done
  gh api "repos/$GITHUB_REPOSITORY/issues/$number/labels" "${label_args[@]}" > /dev/null || true
  echo "$api: pull request #$number opened"
done < "$output/branches.txt"
exit "$failed"
