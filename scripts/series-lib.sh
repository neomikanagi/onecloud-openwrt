#!/usr/bin/env bash
# Shared by the three neomikanagi OpenWrt repos. Keep the copies identical.
# Resolves the newest official v25.12.x tag at build time. Nothing here is a pin.
set -euo pipefail

SERIES_LINE='v25.12.'

series_latest_tag() {
    local url=$1 prefix=$2 re
    re=$(printf '%s' "$prefix" | sed 's/[.[\*^$]/\\&/g')
    git ls-remote --tags --refs "$url" "${prefix}*" \
        | awk -F/ '{print $NF}' \
        | grep -E "^${re}[0-9]+\$" \
        | sort -V | tail -1
}

series_clone() {
    local url=$1 ref=$2 dest=$3
    rm -rf "$dest"
    git clone --depth 1 --branch "$ref" "$url" "$dest"
    git -C "$dest" rev-parse HEAD
}

series_prepend_feed() {
    local feeds=$1 name=$2 url=$3
    grep -q "^src-git ${name} " "$feeds" && return 0
    local tmp
    tmp=$(mktemp)
    printf 'src-git %s %s\n' "$name" "$url" | cat - "$feeds" > "$tmp"
    mv "$tmp" "$feeds"
}
