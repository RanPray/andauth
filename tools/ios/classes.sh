#!/bin/bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Lists the Objective-C methods, with their types, of the programs and frameworks that AuthCompat hooks.
# Usage: classes.sh <iOS root> <out dir>
ROOT=$1 OUT=$2; mkdir -p "$OUT"
case $(uname -m) in aarch64) M=arm64 ;; *) M=x86_64 ;; esac
command -v ipsw >/dev/null || {
  gh release download -R blacktop/ipsw v3.1.764 -p "ipsw_*_linux_$M.tar.gz" -O /tmp/ipsw.tgz || gh release view -R blacktop/ipsw v3.1.764 --json assets --jq '.assets[].name'
  sudo tar -xzf /tmp/ipsw.tgz -C /usr/local/bin ipsw; }
CACHE=$(ls "$ROOT"/private/preboot/Cryptexes/OS/System/Library/Caches/com.apple.dyld/dyld_shared_cache_arm64e* | grep -v '\.' | head -1)
ls "$(dirname "$CACHE")" | head -3; ls -la "$CACHE"
(cd "$ROOT" && find . -name 'appstored' -o -name installd -o -name installcoordinationd -o -name akd -o -name 'libmis*' -o -name accountsd -o -name mobileactivationd -o -name cdpd -o -name storekitd) | tee "$OUT/files.txt"
while read -r f; do [ -f "$ROOT/$f" ] && ipsw class-dump "$ROOT/$f" --no-color > "$OUT/$(basename "$f").h" 2> "$OUT/$(basename "$f").err"; done < "$OUT/files.txt"
for l in AuthKit AppleAccount AppleAccountUI AppleMediaServices AppleMediaServicesUI AppStoreDaemon StoreServices iTunesStore InstallCoordination MobileInstallation AccountsDaemon Accounts \
    CoreCDP CoreCDPInternal CoreCDPUI IDS IDSFoundation AppleIDSSOAuthentication AppleIDAuthSupport RemoteUI MobileActivation iTunesCloud AppleServerAuthentication AAAFoundation; do
  timeout 900 ipsw class-dump "$CACHE" "$l" --no-color > "$OUT/$l.h" 2> "$OUT/$l.err" || echo "$l: $(tail -1 "$OUT/$l.err")"
done
wc -l "$OUT"/*.h
