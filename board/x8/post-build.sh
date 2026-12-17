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

# Build the EXT4 MAIN partition tree. GMenu2X and user data live on MAIN
# (mounted at /mnt), while /usr/share/gmenu2x stays in the rootfs.
MAIN_DIR="$BINARIES_DIR/main"
rm -rf "$MAIN_DIR"
mkdir -p "$MAIN_DIR/gmenu2x/sections/applications" \
    "$MAIN_DIR/apps" "$MAIN_DIR/emus" "$MAIN_DIR/games" "$MAIN_DIR/roms"
if [ -d "$TARGET_DIR/mnt/gmenu2x" ]; then
    cp -a "$TARGET_DIR/mnt/gmenu2x/." "$MAIN_DIR/gmenu2x/"
    rm -rf "$TARGET_DIR/mnt/gmenu2x"
fi
if [ -f "$TARGET_DIR/mnt/.volume.conf" ]; then
    cp -a "$TARGET_DIR/mnt/.volume.conf" "$MAIN_DIR/.volume.conf"
    rm -f "$TARGET_DIR/mnt/.volume.conf"
fi
mkdir -p "$TARGET_DIR/mnt"
ln -sfn mnt/roms "$TARGET_DIR/roms"

cat > "$MAIN_DIR/gmenu2x/sections/applications/expand-main-ext4" <<'EOF'
title=Expand MAIN (EXT4)
description=Grow the EXT4 MAIN partition to fill the SD card on next boot
exec=/usr/sbin/x8-firstboot
params=expand
EOF

chmod 0755 "$TARGET_DIR/usr/sbin/x8-firstboot"

# Boot partition files for genimage (inputpath is BINARIES_DIR).
mkdir -p "$BINARIES_DIR/extlinux"
cp -f "$BOARD_DIR/extlinux/extlinux.conf" "$BINARIES_DIR/extlinux/extlinux.conf"
cp -f "$BOARD_DIR/options.cfg" "$BINARIES_DIR/options.cfg"
