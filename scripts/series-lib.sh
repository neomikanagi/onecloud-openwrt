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

# The PassWall packages follow upstream releases and soon need a newer Go than
# the default of a stable OpenWrt (Xray 26.11 needs 1.27, 25.12 defaults to
# 1.26). The packages feed carries newer compilers next to the default one, and
# a package picks one with golangX.YY/host, as adguardhome does. Point only the
# PassWall packages at the newest. Run after `feeds install`.
# Usage: series_passwall_newest_go <openwrt-tree>
series_passwall_newest_go() {
    local tree=$1 newest makefiles
    newest=$(find "$tree/feeds/packages/lang/golang" -mindepth 1 -maxdepth 1 -type d -name 'golang[0-9]*' -printf '%f\n' \
        | sort -V | tail -1)
    [[ -n $newest ]] || { echo "no golangX.YY in the packages feed" >&2; return 1; }
    makefiles=$(grep -lE '^PKG_BUILD_DEPENDS:=.*\bgolang/host' "$tree"/feeds/passwall_packages/*/Makefile || true)
    [[ -n $makefiles ]] || { echo "no PassWall package uses golang/host any more" >&2; return 1; }
    printf '%s\n' "$makefiles" | xargs sed -i -E "/^PKG_BUILD_DEPENDS:=/s#\bgolang/host#${newest}/host#"
    grep -qE "^PKG_BUILD_DEPENDS:=.*\b${newest}/host" "$tree/feeds/passwall_packages/xray-core/Makefile" \
        || { echo "xray-core does not build with $newest" >&2; return 1; }
    echo "PassWall Go packages build with $newest"
}
