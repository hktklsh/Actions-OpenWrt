#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP
#sed -i 's/192.168.1.1/192.168.50.5/g' package/base-files/files/bin/config_generate

# Modify default theme
#sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# Modify hostname
#sed -i 's/OpenWrt/P3TERX-Router/g' package/base-files/files/bin/config_generate
# 自动定位 360V6 设备树文件并严格对齐当前 U-Boot 的大分区布局
DTS_FILE=$(find target/linux/qualcommax -name "*360*v6*.dts" | head -n 1)
if [ -f "$DTS_FILE" ]; then
  python3 -c '
import sys, re
path = sys.argv[1]
with open(path, "r") as f:
    content = f.read()

# 1. 将 rootfs 的起始偏移和长度同时修改为 <0x01180000 0x05940000>
content = re.sub(
    r"(label\s*=\s*\"rootfs\";\s*reg\s*=\s*<)0x[0-9a-fA-F]+\s+0x[0-9a-fA-F]+(>)",
    r"\g<1>0x01180000 0x05940000\2",
    content
)

# 2. 同步修改对应的 partition@xxx 节点名称为 partition@1180000（避免内核编译 DTC 报地址不匹配警告）
content = re.sub(
    r"partition@[0-9a-fA-F]+(\s*\{\s*label\s*=\s*\"rootfs\";)",
    r"partition@1180000\1",
    content
)

# 3. 删除原厂双系统中的 rootfs_1 分区节点
content = re.sub(
    r"\s*partition@[0-9a-fA-F]+\s*\{\s*label\s*=\s*\"rootfs_1\";[^}]*\};",
    "",
    content
)

with open(path, "w") as f:
    f.write(content)
print("Updated DTS partitions successfully:", path)
' "$DTS_FILE"
fi
