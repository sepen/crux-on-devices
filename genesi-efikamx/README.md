# CRUX on Genesi Efika MX

<img src="this-device.jpg" width="400" />


## Table of contents
- [About this device](#about-this-device)
- [Specifications](#specifications)
- [Installation](#installation)
- [Kernel](#kernel)
- [System](#system)
- [Ports](#ports)
- [Known issues](#known-issues)

See also [U-Boot.md](U-Boot.md) for the serial console, the U-Boot prompt and how to boot a backup kernel.


## About this device

This device was a donation from Genesi to CRUX-ARM.


## Specifications

- Model: Genesi Efika MX Smarttop
- CPU: Freescale i.MX51 rev 3.0 (ARM Cortex-A8, single core) @ 800 MHz
- GPU: AMD Z430 (3D) and Z160 (2D), not used by this setup
- RAM: 512 MB
- Storage: SanDisk pSSD-P2 8 GB on the PATA bus (`pata_imx`, `/dev/sda`), SD card slot (`sdhci-esdhc-imx51`, `/dev/mmcblk0`)
- Ethernet: 10/100 Mbps, ASIX AX88772 connected over USB (`asix`)
- PMIC / RTC: MC13892
- Bootloader: U-Boot 2009.01-2.0.6-efikamx in SPI NOR flash
- Serial console: `ttymxc0`, 115200 8N1


## Installation

U-Boot looks for `boot.scr` in the first partition of the SD card and then of the internal SSD, trying ext2 before FAT. The layout on the SSD is:

| Partition | Size | Filesystem | Content |
| :-------- | :--- | :--------- | :------ |
| `/dev/sda1` | 118 MB | ext3 | `/boot`: `boot.scr`, `uImage` |
| `/dev/sda2` | 7.3 GB | ext4 | root |

Unpack the CRUX 3.8 armhf rootfs on the root partition:

```shell
$ curl -LO https://git.crux.nu/system/crux-rootfs/releases/download/3.8/crux-3.8-armhf.rootfs.tar.xz
$ sudo mount /dev/sda2 /mnt
$ sudo tar -C /mnt -xf crux-3.8-armhf.rootfs.tar.xz
```

The root filesystem can also live on an SD card while the kernel stays on the SSD, see [Boot by hand](U-Boot.md#boot-by-hand).

Then install the [kernel](#kernel) and generate `boot.scr`. The `u-boot-tools` port installs `/boot/boot.script`, the source of `boot.scr`, and `update-uboot` to compile it:

```shell
# cd /boot
# ln -sf uImage-3.2.23-efikamx uImage
# vi boot.script
# update-uboot /boot
```

`boot.script` only sets `console=tty1`. Add the serial port to `bootargs` to follow the boot from there:

```
setenv bootargs console=tty1 console=ttymxc0,115200 root=/dev/sda2 rootwait rw;
```


## Kernel

The device runs **3.2.23** from [genesi/linux-testing](https://github.com/genesi/linux-testing). Use the `linux-efikamx` port from the [overlay](#ports), which builds `uImage` and the modules.

This kernel is too old for the compiler in CRUX 3.8, so the overlay also has GCC 4.8 under `/usr/gcc48`. `prt-get` resolves the whole chain (`gcc48`, `gcc48-binutils`, `gcc48-libgmp`, `gcc48-libmpfr`, `gcc48-libmpc` and `u-boot-tools`):

```shell
$ sudo prt-get depinst gcc48-binutils linux-efikamx
```


## System

### Serial login

Add a getty on the serial port to `/etc/inittab`:

```
s0:12345:respawn:/sbin/agetty 115200 ttymxc0 vt100
```

### zram

With 512 MB of RAM and a slow SSD, compressed swap in RAM helps when building ports. [etc/rc.d/zram](etc/rc.d/zram) sets up 256 MB, using the limited zram interface of the 3.2 kernel:

```shell
$ sudo install -m 755 etc/rc.d/zram /etc/rc.d/zram
```

Add it to `/etc/rc.conf`:

```
SERVICES=(sysklogd zram lo net crond dropbear)
```


## Ports

Install the [efikamx-arm](https://github.com/crux-arm/crux-ports-efikamx-arm) overlay. The file still points to the `3.1` branch, so change it to `3.8`:

```shell
$ sudo wget -P /etc/ports https://raw.githubusercontent.com/crux-arm/crux-ports-efikamx-arm/3.8/efikamx-arm.httpup
$ sudo sed -i 's|/3.1/|/3.8/|' /etc/ports/efikamx-arm.httpup
$ sudo ports -u efikamx-arm
```

Add `prtdir /usr/ports/efikamx-arm` before the other collections in `/etc/prt-get.conf`.

### pkgutils

Use this gist (`arminfo.sh`) to get the CFLAGS for ARM devices:

```shell
$ curl -s https://gist.githubusercontent.com/sepen/4ae1d5e2f7782ba2848ef5806772c7db/raw/044dc807a5719bbe1b8989ed906e7ba11a2a5de9/arminfo.sh | bash
HOSTNAME   efikamx
MODEL      ARMv7 Processor rev 5 (v7l)
FEATURES   swp half thumb fastmult vfp edsp thumbee neon vfpv3
MACHTYPE   arm-unknown-linux-gnueabihf
CFLAGS     -march=armv7-a -mabi=aapcs-linux -mfloat-abi=hard -mtune=cortex-a8 -mfpu=vfpv3-d16
MAKEFLAGS  -j1
```

Use this information to update [/etc/pkgmk.conf](etc/pkgmk.conf).


## Known issues

- **No display driver:** the kernel builds the i.MX framebuffer, but nothing registers the device on this board. Selecting `IMX_HAVE_PLATFORM_IMX_FB` for `MACH_MX51_EFIKA_COMMON` in `arch/arm/mach-mx5/Kconfig` makes it compile, not load. Use the serial console or SSH.
- **Kernel panic in `perf_pmu_register`** at boot: seen with a 3.2.23 build. The config in the overlay has `CONFIG_PERF_EVENTS` disabled.
- **`disagrees about version of symbol`** when loading `m25p80` or `imx_sdma`: the modules in `/lib/modules` come from a different build than the running `uImage`. Install both from the same package.
- **`dhcpcd` stops with `cannot get entropy for arc4random`:** seen with dhcpcd 10.2.2. The 3.2 kernel has no `getrandom()` and no seccomp. A static address in `/etc/rc.d/net` avoids dhcpcd.
- **`unable to open in-memory file: Function not implemented`** when setting the font and keymap: the kernel has no `memfd_create()`. The boot continues.
