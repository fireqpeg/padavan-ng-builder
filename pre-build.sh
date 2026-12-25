#!/bin/bash
set -x

# 1. 1000 MHz Overclock (OC) patch
INIT_FILE="padavan-ng/trunk/linux-3.4.x/arch/mips/rt2880/init.c"
if [ -f "$INIT_FILE" ]; then
    # Lecseréljük a PLL900 feltételes blokkot egy feltétel nélküli 1000 MHz-es PLL beállításra:
    # fbdiv = ((reg >> 4) & 0x7F) + 1  -> 1000 MHz-hez fbdiv = 50 kell -> ((reg >> 4) & 0x7F) = 49 (0x31)
    # 0x31 << 4 = 0x310, az alsó 4 bit megtartásával (reg & ~0x7F0) | (0x31 << 4)
    sed -i 's/#if defined(CONFIG_RALINK_MT7621_PLL900)/#if 1/g' "$INIT_FILE"
    sed -i 's/if ((reg & 0xff) != 0xc2) {/if (((reg >> 4) \& 0x7F) != 0x31) {/g' "$INIT_FILE"
    sed -i 's/reg &= ~(0xff);/reg \&= ~(0x7F << 4);/g' "$INIT_FILE"
    sed -i 's/reg |=  (0xc2);/reg |= (0x31 << 4);/g' "$INIT_FILE"
fi

# 2. Összes IPv6 NAT, Masquerade, NPT, Passthrough (ebtables) és HWNAT IPv6 modul bekapcsolása
IPV6_OPTS=(
    "CONFIG_NF_CONNTRACK_IPV6=m"
    "CONFIG_IP6_NF_IPTABLES=m"
    "CONFIG_IP6_NF_FILTER=m"
    "CONFIG_IP6_NF_MANGLE=m"
    "CONFIG_NF_NAT_IPV6=m"
    "CONFIG_IP6_NF_NAT=m"
    "CONFIG_IP6_NF_TARGET_MASQUERADE=m"
    "CONFIG_IP6_NF_TARGET_NPT=m"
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
                # Ha kommentként (# CONFIG_... is not set) szerepel, átírjuk
                sed -i "s/^# ${key} is not set/${opt}/g" "$cfg"
                # Ha más értékkel (=y vagy =m) szerepel, felülírjuk
                sed -i "s/^${key}=.*/${opt}/g" "$cfg"
                # Ha egyáltalán nem szerepelt a fájlban, hozzáfűzzük a végéhez
                grep -q "^${key}=" "$cfg" || echo "${opt}" >> "$cfg"
            done
        fi
    done
done
