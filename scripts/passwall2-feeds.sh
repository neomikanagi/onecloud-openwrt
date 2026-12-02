#!/usr/bin/env bash
# Prepend PassWall2 feeds. Idempotent. Usage: passwall2-feeds.sh <openwrt-tree>
set -euo pipefail
DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source-path=SCRIPTDIR source=series-lib.sh
. "$DIR/series-lib.sh"
TREE=${1:?Usage: passwall2-feeds.sh <openwrt-tree>}
FEEDS=$TREE/feeds.conf.default
[[ -f $FEEDS ]] || FEEDS=$TREE/feeds.conf
series_prepend_feed "$FEEDS" passwall_packages https://github.com/OpenWrt-Passwall/openwrt-passwall-packages
series_prepend_feed "$FEEDS" passwall2 https://github.com/OpenWrt-Passwall/openwrt-passwall2
echo "passwall2 feeds prepended"
