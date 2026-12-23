#!/usr/bin/env bash
# Compare release trees without checking out any upstream files.
set -euo pipefail
[[ $# == 3 && $1 =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ && $2 =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ && ! -e $3 ]] || exit 2
git clone --quiet --bare --filter=blob:none --depth=1 --branch "$1" https://github.com/omacom/omarchy.git "$3"
git -C "$3" fetch --quiet --depth=1 --filter=blob:none origin "refs/tags/$2:refs/tags/$2"
git -C "$3" diff --no-ext-diff --no-textconv --no-renames --name-status "$1" "$2"
