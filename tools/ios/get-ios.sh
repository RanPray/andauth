#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Unpacks an iOS that Androi runs, straight from Apple's servers, with Androi's own tools, for the checks in
# .github/workflows/ios.yml. Nothing of it is kept in this repository or in a build artifact.
# Usage: get-ios.sh <18.7.2|27.3> <Androi's source, built> <root>
set -eo pipefail
A=$2 ROOT=$3 D=$2/rust/target/release/androi-desktop
case $1 in
  18.7.2) U="https://updates.cdn-apple.com/2025FallFCS/fullrestores/089-20598/F931AA9E-D08B-48D9-BA00-E52F26A230D2/iPhone11,8_18.7.2_22H124_Restore.ipsw"
          OS=043-81469-025 SYS=043-82189-026 DT=n841ap ;;
  27.3)   U="https://updates.cdn-apple.com/2026FallFCS/4c230496-5bab-4de7-ba87-8c403bec5394/iPhone19,2,iPhone19,3,iPhone19,7_27.3_24C69_Restore.ipsw"
          OS=141-81742-101 SYS=141-80755-108 DT=v63ap ;;
  *) echo "unknown iOS $1" >&2; exit 2 ;;
esac
get() { python3 "$A/tools/fetch-member.py" "$U" "$1.dmg.aea" "$2.aea"; "$D" --aea "$2.aea" "$2.dmg"; rm "$2.aea"; }
get $OS os
"$D" --apfs os.dmg --lite "$ROOT" 2>&1 | tail -1
"$A/rust/target/release/androi-ci" apps os.dmg "$ROOT"
rm os.dmg
get $SYS sys
mkdir -p "$ROOT/private/preboot/Cryptexes"
"$D" --apfs sys.dmg "$ROOT/private/preboot/Cryptexes/OS" 2>&1 | tail -1
rm sys.dmg
"$D" --data "$ROOT"
python3 "$A/tools/fetch-member.py" "$U" Firmware/all_flash/DeviceTree.$DT.im4p dt.im4p
mkdir -p "$ROOT/usr/standalone/androi"
"$D" --im4p dt.im4p "$ROOT/usr/standalone/androi/DeviceTree.bin"
rm dt.im4p
chmod -R u+rX "$ROOT"
df -h . | tail -1
