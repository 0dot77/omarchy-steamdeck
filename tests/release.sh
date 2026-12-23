#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
script="$PWD/.github/check-release.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
echo v1.0.0 > upstream-version.txt
git() { echo "git $1"; }
gh() {
    case "$1 ${2:-}" in
        api*) echo "$version" ;;
        'pr list') echo "$existing" ;;
        'pr create') echo proposed ;;
        *) return 1 ;;
    esac
}
check() ( source "$script" )
existing=0
version=v1.0.0
[[ $(check) != *proposed* ]]
version=v1.0.1
existing=1
[[ $(check) != *proposed* ]]
existing=0
[[ $(check) == *proposed* && $(cat upstream-version.txt) == v1.0.1 ]]
version='invalid/tag'
if check; then exit 1; fi
echo 'PASS: unchanged, duplicate, new and malformed release'
