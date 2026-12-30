# 玩客云 OpenWrt

玩客云（Amlogic S805）的官方 OpenWrt 最新稳定版，每月 1 日自动编译，新大版本发布后也自动跟上。内核 6.12，zram 512 MiB lz4。

`main` 只出一套固件（`onecloud-main-*`），包含 HomeProxy（sing-box）、PassWall2（Xray）、AdGuard Home 和 Docker。透明代理只开一套。

时区 `Asia/Tokyo`。LAN 默认 `10.10.10.1`，登录 `root` / `password`。先改密码。只有一个网口，WAN 用 USB 网卡或手机共享，预置在 `eth1`。

第一次刷：`*-emmc.burn.img.xz` 解压后用 Amlogic USB Burning Tool。以后升级：LuCI → 系统 → 备份/升级，刷 `*-sysupgrade.img.gz`。只写 boot 和 rootfs，不动 u-boot。

要用 AdGuard Home，先执行 `/etc/init.d/adguardhome start`，在 `:3000` 完成向导（DNS 端口填 5353）。若已启用 HomeProxy，先关闭它的 DNS 重定向并应用。执行 `series-adguard enable` 后，AdGuard 监听 53 并转给 dnsmasq:5053，两套代理的 DNS 重定向都保持关闭。`series-adguard disable` 恢复 dnsmasq:53。

新大版本编译失败时（`target/` 里的内核配置跟不上最常见），在仓库变量里设 `OPENWRT_SERIES`（如 `v25.12`）暂时停在旧大版本，修好后删掉。
