#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
script="$PWD/.github/check-release.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
echo v1.9.9 > upstream-version.txt
gh() {
    case "$2" in
        repos/omacom/omarchy/releases/latest) echo "$version" ;;
        repos/0dot77/omarchy-steamdeck/pulls*head=0dot77:upstream/"$version") echo "$existing" ;;
        *) return 1 ;;
    esac
}
check() ( source "$script" )
existing=0
version=v1.9.9
[[ $(check) == 'current v1.9.9' ]]
version=v1.10.0
existing=1
[[ $(check) == 'handled v1.10.0' ]]
existing=0
[[ $(check) == 'review v1.9.9 v1.10.0 upstream/v1.10.0' ]]
for version in invalid/tag v1.9.8 v1.01.3 ''; do
    if check 2>/dev/null; then exit 1; fi
done
[[ $(cat upstream-version.txt) == v1.9.9 ]]
echo 'PASS: unchanged, duplicate, new, downgrade, malformed and empty releases'
