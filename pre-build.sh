#!/bin/bash
set -x

INIT_FILE="padavan-ng/trunk/linux-3.4.x/arch/mips/rt2880/init.c"
if [ -f "$INIT_FILE" ]; then
    # Lecseréljük a PLL900 feltételes blokkot egy feltétel nélküli 1040 MHz-es PLL beállításra:
    # fbdiv = ((reg >> 4) & 0x7F) + 1  -> 1040 MHz-hez fbdiv = 52 kell -> ((reg >> 4) & 0x7F) = 51 (0x33)
    # 0x33 << 4 = 0x330, az alsó 4 bit megtartásával (reg & ~0x7F0) | (0x33 << 4)
    sed -i 's/#if defined(CONFIG_RALINK_MT7621_PLL900)/#if 1/g' "$INIT_FILE"
    sed -i 's/if ((reg & 0xff) != 0xc2) {/if (((reg >> 4) \& 0x7F) != 0x33) {/g' "$INIT_FILE"
    sed -i 's/reg &= ~(0xff);/reg \&= ~(0x7F << 4);/g' "$INIT_FILE"
    sed -i 's/reg |=  (0xc2);/reg |= (0x33 << 4);/g' "$INIT_FILE"
fi
