#!/usr/bin/env bash
# Emit one machine-readable decision. Never push or execute upstream code.
set -euo pipefail
repo=0dot77/omarchy-steamdeck
current=$(cat upstream-version.txt)
tag=$(gh api repos/omacom/omarchy/releases/latest --jq 'select(.draft == false and .prerelease == false) | .tag_name')
for version in "$current" "$tag"; do
    [[ $version =~ ^v(0|[1-9][0-9]{0,7})\.(0|[1-9][0-9]{0,7})\.(0|[1-9][0-9]{0,7})$ ]] || {
        echo 'Unexpected release tag' >&2
        exit 1
    }
done
if [[ $current == "$tag" ]]; then echo "current $tag"; exit 0; fi
IFS=. read -r a b c <<< "${current#v}"
IFS=. read -r x y z <<< "${tag#v}"
if ! (( x>a || (x==a && (y>b || (y==b && z>c))) )); then
    echo 'Refusing downgrade' >&2
    exit 1
fi
branch="upstream/$tag"
count=$(gh api "repos/$repo/pulls?base=main&state=all&head=0dot77:$branch" --jq 'length')
[[ $count =~ ^[0-9]+$ ]] || exit 1
if [[ $count == 0 ]]; then
    echo "review $current $tag $branch"
else
    echo "handled $tag"
fi
