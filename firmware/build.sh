#!/bin/sh
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
echo "Source: $work"
git clone --filter=blob:none --no-checkout https://github.com/ollycrossley/nuphy-custom-firmware.git "$work/qmk"
cd "$work/qmk"
git checkout 16bd99621caa17926fb1ba519bd0b2bff7466780
git submodule update --init lib/chibios lib/chibios-contrib lib/printf lib/lufa
git apply "$root/firmware/halo75.patch"
make SKIP_GIT=yes nuphy/halo75_v2/ansi:via TARGET=nuphy_halo75_v2_ansi_battery NUPHY_BATTERY_TELEMETRY=yes
cp nuphy_halo75_v2_ansi_battery.bin "$root/"
