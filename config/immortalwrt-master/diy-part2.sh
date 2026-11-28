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
# 补丁改由 workflow 的 "Prepare mt76 and patch txpower" 步骤应用
# 原因：此阶段 mt76 源码还未解压到 build_dir，无法直接修改
echo "mt7615 补丁将在 prepare 阶段应用"

echo "K2P 配置准备完成"
