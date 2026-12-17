#!/bin/sh
set -e

BOARD_DIR="$(dirname "$0")"
GENIMAGE_TMP="${BUILD_DIR}/genimage.tmp"

rm -rf "${GENIMAGE_TMP}"

MAIN_IMG="${BINARIES_DIR}/main.img"
MAIN_DIR="${BINARIES_DIR}/main"
if [ -d "${BINARIES_DIR}/emus" ]; then
    mkdir -p "${MAIN_DIR}/emus"
    cp -a "${BINARIES_DIR}/emus/." "${MAIN_DIR}/emus/"
fi
if [ -d "${BINARIES_DIR}/retroarch" ]; then
    mkdir -p "${MAIN_DIR}/.retroarch"
    cp -a "${BINARIES_DIR}/retroarch/." "${MAIN_DIR}/.retroarch/"
fi
rm -f "${MAIN_IMG}"
truncate -s 771M "${MAIN_IMG}"
mkfs.ext4 -F -q -L MAIN -d "${MAIN_DIR}" "${MAIN_IMG}"

genimage \
  --rootpath "${TARGET_DIR}" \
  --tmppath "${GENIMAGE_TMP}" \
  --inputpath "${BINARIES_DIR}" \
  --outputpath "${BINARIES_DIR}" \
  --config "${BOARD_DIR}/genimage.cfg"

cd "${BINARIES_DIR}"
gzip -9 -n -c x8-buildroot.img > x8-buildroot.img.gz
sha256sum x8-buildroot.img x8-buildroot.img.gz > SHA256SUMS
