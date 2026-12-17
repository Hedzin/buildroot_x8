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

# Build the EXT4 MAIN partition tree. GMenu2X, emulators and user data live
# on MAIN (mounted at /mnt), while /usr/share/gmenu2x stays in the rootfs.
MAIN_DIR="$BINARIES_DIR/main"
PKGS_TMP="$BUILD_DIR/x8-main-pkgs.tmp"
rm -rf "$PKGS_TMP"
if [ -d "$MAIN_DIR/pkgs" ]; then
    mv "$MAIN_DIR/pkgs" "$PKGS_TMP"
fi
rm -rf "$MAIN_DIR"
mkdir -p "$MAIN_DIR/gmenu2x/sections/applications" \
    "$MAIN_DIR/gmenu2x/sections/emulators" \
    "$MAIN_DIR/gmenu2x/sections/settings" \
    "$MAIN_DIR/apps" "$MAIN_DIR/emus" "$MAIN_DIR/games" "$MAIN_DIR/roms"
if [ -d "$PKGS_TMP" ]; then
    mkdir -p "$MAIN_DIR/pkgs"
    cp -a "$PKGS_TMP/." "$MAIN_DIR/pkgs/"
    rm -rf "$PKGS_TMP"
fi
if [ -d "$BOARD_DIR/main" ]; then
    cp -a "$BOARD_DIR/main/." "$MAIN_DIR/"
fi
if [ -d "$TARGET_DIR/mnt/gmenu2x" ]; then
    cp -a "$TARGET_DIR/mnt/gmenu2x/." "$MAIN_DIR/gmenu2x/"
fi
if [ -f "$TARGET_DIR/mnt/.volume.conf" ]; then
    cp -a "$TARGET_DIR/mnt/.volume.conf" "$MAIN_DIR/.volume.conf"
fi
mkdir -p "$TARGET_DIR/mnt"
ln -sfn mnt/roms "$TARGET_DIR/roms"

# Install standalone .ipk emulators from main/pkgs directly into MAIN.
IPK_TMP="$BUILD_DIR/x8-ipk-extract.tmp"
if [ -d "$MAIN_DIR/pkgs" ]; then
    for ipk in "$MAIN_DIR"/pkgs/*.ipk; do
        [ -f "$ipk" ] || continue
        rm -rf "$IPK_TMP"
        mkdir -p "$IPK_TMP"
        ar p "$ipk" data.tar.gz | tar -xzf - -C "$IPK_TMP"
        if [ -d "$IPK_TMP/mnt" ]; then
            cp -a "$IPK_TMP/mnt/." "$MAIN_DIR/"
        fi
    done
    rm -rf "$IPK_TMP"
fi

# Attach per-emulator icons to the .lnk files extracted from IPK packages.
for ipk_link in "$MAIN_DIR"/gmenu2x/sections/emulators/*.lnk; do
    [ -f "$ipk_link" ] || continue
    link_name="${ipk_link##*/}"
    link_name="${link_name%.lnk}"
    if [ -f "$MAIN_DIR/icons/$link_name.png" ] && ! grep -q '^icon=' "$ipk_link"; then
        printf 'icon=/mnt/gmenu2x/icons/%s.png\n' "$link_name" >> "$ipk_link"
    fi
done

chmod 0755 "$TARGET_DIR/usr/sbin/x8-firstboot" "$TARGET_DIR/usr/bin/retroarch-setup"

# Boot partition files for genimage (inputpath is BINARIES_DIR).
mkdir -p "$BINARIES_DIR/extlinux"
cp -f "$BOARD_DIR/extlinux/extlinux.conf" "$BINARIES_DIR/extlinux/extlinux.conf"
cp -f "$BOARD_DIR/options.cfg" "$BINARIES_DIR/options.cfg"
