#!/bin/bash
set -x

# 1. 1000 MHz Overclock (OC) patch
INIT_FILE="padavan-ng/trunk/linux-3.4.x/arch/mips/rt2880/init.c"
if [ -f "$INIT_FILE" ]; then
    sed -i 's/#if defined(CONFIG_RALINK_MT7621_PLL900)/#if 1/g' "$INIT_FILE"
    sed -i 's/if ((reg & 0xff) != 0xc2) {/if (((reg >> 4) \& 0x7F) != 0x31) {/g' "$INIT_FILE"
    sed -i 's/reg &= ~(0xff);/reg \&= ~(0x7F << 4);/g' "$INIT_FILE"
    sed -i 's/reg |=  (0xc2);/reg |= (0x31 << 4);/g' "$INIT_FILE"
fi

# 2. 3.4-es kernel kompatibilis IPv6 NAT (SNAT), ebtables és HWNAT IPv6 modulok
IPV6_OPTS=(
    "CONFIG_NF_CONNTRACK_IPV6=m"
    "CONFIG_IP6_NF_IPTABLES=m"
    "CONFIG_IP6_NF_FILTER=m"
    "CONFIG_IP6_NF_MANGLE=m"
    "CONFIG_NF_NAT_IPV6=m"
    "CONFIG_IP6_NF_NAT=m"
    "CONFIG_BRIDGE_NF_EBTABLES=m"
    "CONFIG_BRIDGE_EBT_IP6=m"
    "CONFIG_BRIDGE_EBT_T_BROUTE=m"
    "CONFIG_BRIDGE_EBT_T_FILTER=m"
    "CONFIG_BRIDGE_EBT_T_NAT=m"
    "CONFIG_RA_HW_NAT_IPV6=y"
)

find padavan-ng/trunk/configs/boards -iname "*DIR-860L*" -type d | while read -r dir; do
    for cfg in "$dir"/*.config; do
        if [ -f "$cfg" ]; then
            for opt in "${IPV6_OPTS[@]}"; do
                key="${opt%%=*}"
                sed -i "s/^# ${key} is not set/${opt}/g" "$cfg"
                sed -i "s/^${key}=.*/${opt}/g" "$cfg"
                grep -q "^${key}=" "$cfg" || echo "${opt}" >> "$cfg"
            done
        fi
    done
done
