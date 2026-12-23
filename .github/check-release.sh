#!/usr/bin/env bash
set -euo pipefail
tag=$(gh api repos/omacom/omarchy/releases/latest --jq .tag_name)
[[ $tag =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo 'Unexpected release tag'; exit 1; }
current=$(cat upstream-version.txt)
echo "Tracked $current, upstream $tag"
[[ $current != "$tag" ]] || exit 0
branch="upstream/$tag"
existing=$(gh pr list --state all --head "$branch" --json number --jq 'length')
[[ $existing == 0 ]] || exit 0
git switch -c "$branch"
printf '%s\n' "$tag" > upstream-version.txt
git add upstream-version.txt
git -c user.name='github-actions[bot]' -c user.email='41898282+github-actions[bot]@users.noreply.github.com' commit \
  -m "Track Omarchy $tag for Steam Deck compatibility review" \
  -m $'Tested: Bash fixture checks\nNot-tested: Steam Deck LCD hardware'
git push origin "$branch"
gh pr create --base main --head "$branch" --title "Review Omarchy $tag on Steam Deck LCD" \
  --body "https://github.com/omacom/omarchy/releases/tag/$tag

Tracking only. Review boot with and without a dock, disk unlock, display, touch, controls, Wi-Fi, sound and suspend before claiming compatibility."
