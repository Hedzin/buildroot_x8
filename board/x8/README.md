# X8 Buildroot configuration (`buildroot_x8`)

Fork of [MiyooCFW/buildroot](https://github.com/MiyooCFW/buildroot) (Buildroot
2022.02.9) for the X8 handheld (Allwinner F1C100s / ARM926EJ-S).

## Toolchain sync with X8 musl SDK

`configs/x8_musl_sdk_defconfig` reproduces the prebuilt musl SDK used for the
X8 port (`MiyooCFW/toolchain` tag `v2.0.0`, commit `f028c30`, reported by GCC
as `Buildroot -gf028c30`):

| Option | Value |
|---|---|
| Target | ARM926EJ-S, little-endian, soft-float, ARM mode, EABI (aapcs-linux) |
| Toolchain vendor/prefix | `buildroot` / `arm-buildroot-linux-musleabi` |
| GCC | 10.3.0 (backported package in `package/gcc/10.3.0`) |
| C library | musl 1.2.2 |
| Linux headers | 4.14 |
| Libraries | static (`BR2_STATIC_LIBS=y`) |
| Languages | C, C++ (`BR2_TOOLCHAIN_BUILDROOT_CXX=y`), LTO enabled |
| Optimization | `-fno-PIC -march=armv5te -mtune=arm926ej-s` |
| SSP / RELRO | disabled (`BR2_SSP_NONE`, `BR2_RELRO_NONE`) |
| musl compat headers | enabled (`BR2_PACKAGE_MUSL_COMPAT_HEADERS=y`) |

GCC 10.3.0 carries the same no-PIC libgcc patches as the original SDK source
(`0006-noPIC-picflagm4.patch`, `Disable-fPIC-libgcc-Makefile.patch`,
`Force-NoPIC-libgcc-configfile.patch`). The default `gcc 10.x` option remains
10.4.0; select the `gcc 10.3 (X8 SDK sync)` choice via
`BR2_GCC_VERSION_10_3=y`.

## Full X8 firmware image (`configs/x8_musl_defconfig`)

`configs/x8_musl_defconfig` builds a bootable X8 firmware image end-to-end
with the internal Buildroot toolchain (GCC 10.3.0, musl 1.2.2, Linux headers
4.14; shared libraries for the target rootfs):

- Linux kernel `kernel_x8` commit `ad54a5a31...`, `x8_defconfig`, DTS
  `allwinner/suniv-f1c100s-x8` (GitHub archive tarball);
- U-Boot `uboot_x8` commit `d1960099...`, `x8_sd_defconfig`, SPL
  `u-boot-sunxi-with-spl.bin` (GitHub archive tarball);
- BusyBox (BusyBox init), SDL 1.2.15 (fbcon + OSS audio), SDL_ttf, freetype,
  libpng, DejaVu fonts;
- `package/gmenu2x-x8`: our `GMenu2X_X8` fork built from the sibling
  `../GMenu2X_X8` submodule (`--enable-platform=x8 --disable-inotify
  --disable-cpufreq`), installed to `/mnt/gmenu2x/gmenu2x` with its
  800x480 skin/translations under `/usr/share/gmenu2x`;
- rootfs overlay `../rootfs-x8/rootfs` (X8 `/etc/inittab`,
  `/etc/init.d/rcS`, `/etc/main`, `/sbin/poweroff`, `/sbin/reboot`,
  `/usr/sbin/x8-firstboot`);
- `board/x8/post-build.sh` installs DejaVuSansCondensed into
  `/usr/share/fonts/truetype/dejavu/` (path expected by GMenu2X), sets
  `backlightTimeout=0`, stages `/mnt` contents (GMenu2X binary, `.volume.conf`,
  empty `apps/emus/games/roms` dirs and the "Expand MAIN (EXT4)" link) into
  `$BINARIES_DIR/main`, and stages `extlinux/extlinux.conf` + `options.cfg`
  for the boot partition;
- e2fsprogs (`mke2fs`, `e2fsck`, `resize2fs`) and util-linux (`sfdisk`,
  `blkid`, `partx`, `blockdev`) added to the target for native EXT4
  maintenance;
- ext4 rootfs image (`rootfs.ext4`, label `rootfs`, 381 MiB), ext4 MAIN
  image (`main.img`, label `MAIN`, 771 MiB, populated) and SD image
  `x8-buildroot.img` (MBR):
  - U-Boot at offset 0x2000 (not in partition table);
  - p1 FAT32 `BOOT`, 64 MiB (start sector 2048): `zImage`,
    `suniv-f1c100s-x8.dtb`, `extlinux/extlinux.conf`, `options.cfg`;
  - p2 ext4 `rootfs`, 381 MiB (start 133120), mounted as `/dev/mmcblk1p2`;
  - p3 swap, 256 MiB (start 913408);
  - p4 ext4 `MAIN`, 771 MiB in the image (start 1437696), mounted at `/mnt`;
    `/roms` is a symlink to `/mnt/roms`; no Btrfs anywhere;
- `/usr/sbin/x8-firstboot` runs as a sysinit before `/etc/main`:
  - verifies p4 is ext4 and formats it with `mke2fs -t ext4` if unformatted;
    mounts it at `/mnt`;
  - on first boot grows p4 to the end of the SD card with
    `sfdisk --force --no-reread -N 4`, refreshes the table with `partx -u`
    and runs `resize2fs` online (MBR, last partition; idempotent marker
    `/mnt/.firstboot.completed`);
  - the GMenu2X link "Expand MAIN (EXT4)" runs `x8-firstboot expand`, which
    schedules the same growth for the next boot via
    `/etc/x8-expand-main.request`;
- `board/x8/post-image.sh` creates `main.img` (`truncate -s 771M` +
  `mkfs.ext4 -d "$BINARIES_DIR/main" -L MAIN`), runs `genimage`, then creates
  `x8-buildroot.img.gz` and `SHA256SUMS`.

### Build

Run from the superproject checkout with the X8 submodules initialized
(`GMenu2X_X8`, `buildroot_x8`, `rootfs-x8`, and `kernel_x8`/`uboot_x8` are
pinned by commit in the defconfig/tarball URLs):

```sh
cd buildroot_x8
make x8_musl_defconfig
make
```

Output files in `output/images/`: `x8-buildroot.img`, `x8-buildroot.img.gz`,
`SHA256SUMS`, `zImage`, `suniv-f1c100s-x8.dtb`,
`u-boot-sunxi-with-spl.bin`, `rootfs.ext4`.

Notes:
- The buildroot build itself needs Linux/WSL (case-sensitive FS); on Windows
  work in WSL.
- `BR2_ROOTFS_OVERLAY="../rootfs-x8/rootfs"` and
  `GMENU2X_X8_SITE=$(TOPDIR)/../GMenu2X_X8` expect the sibling X8
  submodules of the `files/miyoo-cfw-x8` superproject (or equivalent
  symlinks).
- `x8_musl_sdk_defconfig` (static SDK) and the firmware defconfig share GCC
  10.3.0/musl 1.2.2/ARM926EJ-S configuration; only library linkage differs
  (static SDK vs shared firmware rootfs).

## Emulators (MiyooCFW full path, variant A)

`x8_musl_defconfig` also builds the MiyooCFW emulator stack:

- RetroArch (`BR2_PACKAGE_RETROARCH`, ALSA libs, SDL_image/mixer/gfx/sound)
  built with `Makefile.miyoo` from `package/miyoo/retroarch`;
- 70 libretro cores (`BR2_PACKAGE_LIBRETRO_*`, built from upstream git
  packages) installed to `/.retroarch/cores` in MAIN together with
  `core_info`, `assets/rgui` and `database`;
- 7 prebuilt standalone emulators from upstream `.ipk` releases
  (`ipk-drpocketsnes`, `ipk-fceux`, `ipk-gambatte`, `ipk-gngeo`, `ipk-gpsp`,
  `ipk-pcsx_rearmed` -> `/emus/pcsx/pcsx`, `ipk-race`), unpacked by
  `post-build.sh` into `/emus/<name>/` with their GMenu2X `.lnk` files;
- static MAIN files in `board/x8/main/`: RetroArch cfgs, GMenu2X links
  (`emulators/retroarch`, `emulators/retroarch_history`,
  `settings/retroarch_update`) and `applications/expand-main-ext4`;
- `/usr/bin/retroarch-setup` from MiyooCFW rootfs; `x8-firstboot` prepares
  `gmenu2x/sections/{emulators,applications,settings}` and, on first boot or
  when `gmenu2x/sections/cores` is missing, runs
  `retroarch-setup -d update` + `-d lock` so core `.ra` links appear.

Excluded from the first X8 build because of fetch/build failures:
`LIBRETRO_ARDUOUS` (sha256 mismatch, no source mirror),
`LIBRETRO_MRBOOM` (git fetch hang), `LIBRETRO_PCSX_REARMED` (gnulib
submodule hang; standalone `pcsx` IPK still included),
`LIBRETRO_PICODRIVE` (large miniaudio submodule hang),
`LIBRETRO_SCUMMVM` (submodule dependency configuration fails under
Buildroot; `LIBRETRO_SCUMMVM_LEGACY` is included),
`LIBRETRO_TIC80` (huge recursive submodule clone). Local `.hash` files for
git-based cores were recalculated for the tarballs generated by this build
(chailove, ecwolf, fake08, freechaf, jaxe, minivmac, uw8, vaporspec, wasm4).
In WSL `wget` was temporarily wrapped with `curl` and git low-speed timeouts
were set to survive slow GitHub downloads.

Build result: 70 `.so` cores, `/emus/retroarch/retroarch` (2.4 MB),
7 standalone emulators, 295 `core_info` entries, `/usr/bin/retroarch-setup`
and `/usr/sbin/x8-firstboot` executable in rootfs. GMenu2X core `.ra` links
are generated on the device by `retroarch-setup` at first boot (not present
in `main.img`).
