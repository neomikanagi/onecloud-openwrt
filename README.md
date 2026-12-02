# 玩客云 OpenWrt

玩客云（Amlogic S805）的官方 OpenWrt 最新 `v25.12.x`。内核 6.6，zram 512 MiB lz4。

| 分支 | 里面有什么 |
|---|---|
| `main` | HomeProxy（sing-box）、Docker |
| `passwall2` | PassWall2（Xray）+ AdGuard Home、Docker |

时区 `Asia/Tokyo`。LAN 默认 `10.10.10.1`，登录 `root` / `password`。先改密码。只有一个网口，WAN 用 USB 网卡或手机共享，预置在 `eth1`。

第一次刷：`*-emmc.burn.img.xz` 解压后用 Amlogic USB Burning Tool。以后升级：LuCI → 系统 → 备份/升级，刷 `*-sysupgrade.img.gz`。只写 boot 和 rootfs，不动 u-boot。

`passwall2` 镜像的 AdGuard 先在 `:3000` 完成向导（DNS 端口填 5353），再执行 `series-adguard enable`。
