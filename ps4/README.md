# Mesa 26.2.2 for PS4 FreeBSD

This repository starts from the Mesa 26.2.2 release source. The base commit
was imported from the same `mesa-26.2.2.tar.xz` archive used on the PS4
(SHA256 `eeb29ca7e56cfaa8e8a79538dcf834e3b18e501c31bef5145e959ea437cc4216`).
The next commit adds the PS4 Liverpool GPU (PCI `1002:9920`) to radeonsi.

## Current hardware path

`0x9920` maps to Mesa's `BONAIRE` family. On the tested PS4 this loads
`radeonsi` with ACO and gives an accelerated Xorg glamor desktop and an HDMI
greeter. The GPU is a Liverpool/ARUBA variant, so BONAIRE is a compatibility
mapping, not a claim that the silicon is a Bonaire GPU. Occasional GPU VM
faults remain under this mapping. The alternative ARUBA/GFX6 and ARUBA/GFX7
paths tested so far did not produce a usable greeter. Their experimental
support code is retained in the Radeon winsys, but the PCI ID does not select
it. Do not add `0x9920` to `r600_pci_ids.h`: that causes the loader to choose
the incompatible r600 driver.

## Build on the PS4

The tested system is FreeBSD 15.2 with LLVM 19, `meson`, `ninja`, `cmake`,
`bison`, `flex`, `pkgconf`, Python 3.12, Mako and PyYAML installed. LLVM 19
must include its R600 backend.

```sh
cd /root/ps4-mesa
sh ps4/build-freebsd.sh
sh ps4/install-freebsd.sh
service lightdm restart
```

The build script configures only `llvmpipe`, `r300`, `r600` and `radeonsi` and
uses three build jobs by default. Override with `JOBS=...` if desired. The
installer copies the Gallium library and DRI shims to `/usr/local/lib`; it
does not register them with `pkg`. Rebuild and reinstall after a Mesa package
upgrade replaces those files. Xorg should use the `modesetting` driver.

On this PS4, the installed build identified itself in Xorg as
`radeonsi, bonaire, ACO, DRM 2.50, 15.2-STABLE` with Mesa 26.2.2. The
separate PS4 `drm-kmod` repository supplies the matching `radeonkms.ko`.
