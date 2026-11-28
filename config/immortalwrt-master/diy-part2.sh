#!/bin/bash
#============================================================================================
# Phicomm K2P (MT7621 + MT7615DN) 专用编译脚本
#   - 目标：ramips/mt7621  phicomm_k2p
#   - 补丁：mt7615 ext-PA target power 强制 0x14 (20 dBm)，依据 openwrt/mt76 issue #531
#============================================================================================

# root 默认密码设为 password（与原厂一致）
sed -i 's/root:::0:99999:7:::/root:$1$V4UetPzk$CYXluq4wUazHjmCDBCqXF.::0:99999:7:::/g' package/base-files/files/etc/shadow

# 版本标识
sed -i "s|DISTRIB_REVISION='.*'|DISTRIB_REVISION='R$(date +%Y.%m.%d)'|g" package/base-files/files/etc/openwrt_release
echo "DISTRIB_SOURCECODE='immortalwrt-k2p'" >> package/base-files/files/etc/openwrt_release

# ------------------------------- K2P 目标配置 -------------------------------
# 覆盖 workflow 传入的 config，make defconfig 会自动补齐依赖
cat > .config <<'EOF'
CONFIG_TARGET_ramips=y
CONFIG_TARGET_ramips_mt7621=y
CONFIG_TARGET_ramips_mt7621_DEVICE_phicomm_k2p=y
CONFIG_TARGET_DEVICE_ramips_mt7621_DEVICE_phicomm_k2p=y
CONFIG_TARGET_MULTI_PROFILE=y

CONFIG_PACKAGE_luci=y
CONFIG_PACKAGE_luci-app-firewall=y
CONFIG_PACKAGE_luci-app-package-manager=y
CONFIG_PACKAGE_luci-app-https-dns-proxy=y
CONFIG_PACKAGE_luci-app-adblock=y
CONFIG_PACKAGE_luci-app-sqm=y
CONFIG_PACKAGE_luci-app-watchcat=y
CONFIG_PACKAGE_luci-app-wol=y
CONFIG_PACKAGE_https-dns-proxy=y
CONFIG_PACKAGE_adblock=y
CONFIG_PACKAGE_sqm-scripts=y
CONFIG_PACKAGE_watchcat=y
CONFIG_PACKAGE_etherwake=y
CONFIG_PACKAGE_tcpdump=y
CONFIG_PACKAGE_iperf3=y
CONFIG_PACKAGE_kmod-nft-fullcone=y
CONFIG_PACKAGE_iptables-nft=y
CONFIG_PACKAGE_iptables-mod-ipopt=y
CONFIG_PACKAGE_luci-theme-argon=y
EOF

# ------------------------------- mt7615 功率补丁 -------------------------------
MT76_INIT=$(find . -path "*mt7615/init.c" 2>/dev/null | head -1)
echo "mt76 init.c => ${MT76_INIT}"

if [ -n "$MT76_INIT" ]; then
    cp "$MT76_INIT" /tmp/init.c.bak
    sed -i 's|target_power = max(target_power, eep\[index\]);|eep[index] = 0x14; target_power = max(target_power, eep[index]);|' "$MT76_INIT"
    if grep -q "eep\[index\] = 0x14" "$MT76_INIT"; then
        echo "PATCH OK:"
        grep -n "eep\[index\] = 0x14" "$MT76_INIT"
    else
        echo "PATCH FAILED — 源码结构与预期不符，回滚并中止编译"
        cp /tmp/init.c.bak "$MT76_INIT"
        exit 1
    fi
else
    echo "PATCH FAILED — 找不到 mt7615/init.c"
    exit 1
fi

echo "K2P 配置与补丁准备完成"
