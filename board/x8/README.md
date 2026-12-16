# X8 Buildroot fork (`buildroot_x8`)

Fork of [MiyooCFW/buildroot](https://github.com/MiyooCFW/buildroot) (Buildroot
2022.02.9) for the X8 handheld (Allwinner F1C100s / ARM926EJ-S).

## Toolchain sync with X8 musl SDK

`configs/x8_musl_sdk_defconfig` is synchronized with the prebuilt musl SDK
used for the X8 port (`MiyooCFW/toolchain` tag `v2.0.0`, commit `f028c30`,
reported by GCC as `Buildroot -gf028c30`):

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

Build the SDK (Linux/WSL host):

```sh
make x8_musl_sdk_defconfig
make sdk
```

Expected output:
`output/images/arm-buildroot-linux-musleabi_sdk-buildroot.tar.gz`.

Note: this initial config reproduces the toolchain only. The full X8 rootfs /
kernel / U-Boot Buildroot integration is a later step; the current
`files/miyoo-cfw-x8/rootfs-x8/build-miyoo-x8.sh` pipeline continues to use the
prebuilt MiyooCFW 2.0 musl rootfs + this SDK.
