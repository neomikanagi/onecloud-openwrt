#!/bin/bash
# Runs inside the OpenWrt tree after `feeds install`.
# Usage: diy-part2.sh [LAN_IP] [use_ccache]
set -euo pipefail

LAN_IP="${1:-10.10.10.1}"
USE_CCACHE="${2:-true}"
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)

CFG=package/base-files/files/bin/config_generate

# shellcheck source-path=SCRIPTDIR source=series-lib.sh
. "${ROOT}/scripts/series-lib.sh"
PROXY=$(tr -d '[:space:]' < "${ROOT}/config/proxy")
if [[ "${PROXY}" == homeproxy ]]; then
    series_add_homeproxy "${PWD}"
else
    series_passwall_newest_go "${PWD}"
fi

# luci-app-dockerman depends on ttyd. This series does not ship a web terminal.
DM=feeds/luci/applications/luci-app-dockerman/Makefile
if [[ -f $DM ]]; then
    sed -i -E '/^[[:space:]]*\+ttyd[[:space:]]*\\?[[:space:]]*$/d' "$DM"
fi

# LAN address
sed -i "s/192\.168\.1\.1/${LAN_IP}/g" "$CFG"

# Hostname. Timezone (Asia/Tokyo) is set in files/etc/uci-defaults/99-onecloud:
# 25.12's config_generate uses timezone='GMT0', so sed on timezone='UTC' misses.
sed -i "s/hostname='OpenWrt'/hostname='OneCloud'/g" "$CFG"

# Same NTP set as the other two devices.
sed -i 's/0\.openwrt\.pool\.ntp\.org/162.159.200.123/' "$CFG"
sed -i 's/1\.openwrt\.pool\.ntp\.org/216.239.35.0/' "$CFG"
sed -i 's/2\.openwrt\.pool\.ntp\.org/ntp.nict.jp/' "$CFG"
sed -i 's/3\.openwrt\.pool\.ntp\.org/162.159.200.1/' "$CFG"

# Default root password: "password". Change it on first login.
sed -i 's|^root:::0:99999:7:::|root:$1$V4UetPzk$CYXluq4wUazHjmCDBCqXF.::0:99999:7:::|' \
	package/base-files/files/etc/shadow

# Version stamp
if [ -f package/base-files/files/etc/openwrt_release ]; then
	sed -i "s|DISTRIB_REVISION='.*'|DISTRIB_REVISION='R$(date +%Y.%m.%d)'|g" \
		package/base-files/files/etc/openwrt_release
fi

# ccache
sed -i '/CONFIG_DEVEL/d;/CONFIG_CCACHE/d' .config
if [ "${USE_CCACHE}" = "true" ]; then
	printf 'CONFIG_DEVEL=y\nCONFIG_CCACHE=y\n' >> .config
fi

echo "diy-part2: LAN=${LAN_IP} ccache=${USE_CCACHE}"
