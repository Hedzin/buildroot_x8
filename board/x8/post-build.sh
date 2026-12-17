#!/bin/sh
set -e

BOARD_DIR="$(dirname "$0")"

# GMenu2X looks for DejaVu under /usr/share/fonts/truetype/dejavu/
mkdir -p "$TARGET_DIR/usr/share/fonts/truetype/dejavu"
if [ -f "$TARGET_DIR/usr/share/fonts/dejavu/DejaVuSansCondensed.ttf" ]; then
    cp -a "$TARGET_DIR/usr/share/fonts/dejavu/DejaVuSansCondensed.ttf" \
        "$TARGET_DIR/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed.ttf"
    ln -sf DejaVuSansCondensed.ttf \
        "$TARGET_DIR/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
elif [ -f "$TARGET_DIR/usr/share/fonts/dejavu/DejaVuSans.ttf" ]; then
    cp -a "$TARGET_DIR/usr/share/fonts/dejavu/DejaVuSans.ttf" \
        "$TARGET_DIR/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
fi

# X8 default: do not blank the screen while idle yet.
if [ -f "$TARGET_DIR/usr/share/gmenu2x/gmenu2x.conf" ]; then
    sed -i 's/^backlightTimeout=.*/backlightTimeout=0/' \
        "$TARGET_DIR/usr/share/gmenu2x/gmenu2x.conf"
fi

# Boot partition files for genimage (inputpath is BINARIES_DIR).
mkdir -p "$BINARIES_DIR/extlinux"
cp -f "$BOARD_DIR/extlinux/extlinux.conf" "$BINARIES_DIR/extlinux/extlinux.conf"
cp -f "$BOARD_DIR/options.cfg" "$BINARIES_DIR/options.cfg"
