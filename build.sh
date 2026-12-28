#!/usr/bin/env bash
# Builds in the Linux filesystem so package permissions are right under WSL.
set -euo pipefail
export THEOS="${THEOS:-$HOME/theos}"
src="$(cd "$(dirname "$0")" && pwd)"
work="$HOME/.cache/statusbar27-build"
mkdir -p "$work"
find "$work" -mindepth 1 -maxdepth 1 ! -name .theos -exec rm -rf {} +
tar -C "$src" --exclude=./packages --exclude=./.theos -cf - . | tar -C "$work" --no-same-permissions -xf -
find "$work" -path "$work/.theos" -prune -o -type d -exec chmod 755 {} + -o -type f -exec chmod 644 {} +
make -C "$work" clean package FINALPACKAGE=1 "$@"

# Every binary must be arm64e with the versioned ABI bit (cpusubtype 0x80000002).
for bin in "$work"/.theos/_/var/jb/Library/MobileSubstrate/DynamicLibraries/StatusBar27.dylib \
           "$work"/.theos/_/var/jb/Library/PreferenceBundles/StatusBar27Prefs.bundle/StatusBar27Prefs; do
    header="$(od -An -tx1 -N12 "$bin" | tr -d ' \n')"
    if [ "$header" != "cffaedfe0c00000102000080" ]; then
        echo "error: $bin has an outdated arm64e ABI ($header)" >&2
        exit 1
    fi
done

mkdir -p "$src/packages"
cp "$work"/packages/*.deb "$src/packages/"
