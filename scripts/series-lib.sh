#!/usr/bin/env bash
# Shared by the three neomikanagi OpenWrt repos. Keep the copies identical.
# Builds take the newest official stable release, including a new series
# (vX.Y.0) once it is tagged. To hold a device on one series, set the GitHub
# repository variable OPENWRT_SERIES (for example v25.12); unset means follow.
set -euo pipefail

# shellcheck disable=SC2034 # read by the scripts that source this file
SERIES_LINE=${OPENWRT_SERIES:-}

# Newest stable vX.Y.Z tag; release candidates are skipped.
# Usage: series_latest_tag <git-url> [series]
series_latest_tag() {
    local url=$1 series=${2:-} re
    series=${series%.}
    re='^v[0-9]+\.[0-9]+\.[0-9]+$'
    if [[ -n $series ]]; then
        re="^$(printf '%s' "$series" | sed 's/[.[\*^$]/\\&/g')\\.[0-9]+\$"
    fi
    git ls-remote --tags --refs "$url" "${series:-v}*" \
        | awk -F/ '{print $NF}' \
        | { grep -E "$re" || true; } \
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

# HomeProxy is in no official OpenWrt feed. Run after `feeds install`.
# Usage: series_add_homeproxy <openwrt-tree>
series_add_homeproxy() {
    local tree=$1
    rm -rf "$tree/package/homeproxy"
    git clone --depth 1 https://github.com/immortalwrt/homeproxy.git "$tree/package/homeproxy"
}
