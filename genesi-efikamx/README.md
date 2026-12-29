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
- WiFi: 802.11n, Ralink `13d3:3273` connected over USB (`rt2800usb`)
- Video: HDMI, SII9022 transmitter (`imx-drm`, `siihdmi`)
- Audio: SGTL5000 codec, internal speaker and output jack (`sgtl5000-audio`)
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
# ln -sf uImage-3.2.102-efikamx uImage
# vi boot.script
# update-uboot /boot
```

The `boot.script` from the port only sets `console=tty1`. [The one on this device](boot/boot.script) also sends the boot messages to the serial port:

```
setenv bootargs console=tty1 console=ttymxc0,115200 root=/dev/sda2 rootwait rw earlyprintk;
```

Other configuration files from this device: [/etc/fstab](etc/fstab), [/etc/rc.conf](etc/rc.conf), [/etc/pkgmk.conf](etc/pkgmk.conf) and [/etc/prt-get.conf](etc/prt-get.conf).


## Kernel

The device runs **3.2.102** from [sepen/linux-3.x-efikamx](https://github.com/sepen/linux-3.x-efikamx), a fork of [genesi/linux-testing](https://github.com/genesi/linux-testing) with these changes:

- HDMI console, with the display drivers from Genesi's `ipukms-testing` branch ([PR 1](https://github.com/sepen/linux-3.x-efikamx/pull/1))
- PIE programs such as `bash` no longer fail at random when they start ([PR 2](https://github.com/sepen/linux-3.x-efikamx/pull/2))
- It builds with current versions of perl and the host tools ([PR 3](https://github.com/sepen/linux-3.x-efikamx/pull/3))
- Onboard audio ([PR 4](https://github.com/sepen/linux-3.x-efikamx/pull/4))
- The fixes of the last stable 3.2 kernel, from 3.2.23 to 3.2.102 ([PR 7](https://github.com/sepen/linux-3.x-efikamx/pull/7))

Use the `linux-efikamx` port from the [overlay](#ports), which builds `uImage` and the modules from the [v3.2.102-20261229](https://github.com/sepen/linux-3.x-efikamx/releases/tag/v3.2.102-20261229) release. Its config also enables the external USB ports (`CONFIG_USB_ULPI`), needed for a USB keyboard, and `CONFIG_HIDRAW`, needed for the Logitech Unifying receivers. Bluetooth is not enabled.

The internal speaker and the headphone jack work. To keep the volume between boots, install `alsa-utils`, run `alsactl store` once and add `alsa` to `SERVICES` in `/etc/rc.conf`.

This kernel is too old for the compiler in CRUX 3.8, so the overlay also has GCC 4.8 under `/usr/gcc48`. `prt-get` resolves the whole chain (`gcc48`, `gcc48-binutils`, `gcc48-libgmp`, `gcc48-libmpfr`, `gcc48-libmpc` and `u-boot-tools`):

```shell
$ sudo prt-get depinst gcc48-binutils linux-efikamx
```


## System

### Serial login

To log in from the serial port too, add a getty to `/etc/inittab`:

```
s0:12345:respawn:/sbin/agetty 115200 ttymxc0 vt100
```

### Locale

Remove the `#` from the locales you want in `/etc/locale.gen`, for example `es_ES.UTF-8 UTF-8`, and generate them:

```shell
$ sudo locale-gen
```

Then add this line to `/etc/profile` and log in again:

```shell
export LANG=es_ES.UTF-8
```

`LANG` in `/etc/rc.conf` is not enough, because `/etc/rc` only uses it while the system starts.

### Network and WiFi firmware

The `eudev-extras` port from the [overlay](#ports), a dependency of `linux-efikamx`, installs the udev rules that this kernel needs:

- They load the WiFi firmware, because the 3.2 kernel asks udev for it and eudev no longer does that. The firmware itself, `rt2870.bin`, comes from the `linux-firmware` port, which you have to install.
- They keep the names `eth0` and `wlan0`. Without them, eudev 3.2.15 renames USB network cards after their MAC address (`enx...`) and `/etc/rc.d/net` can't find `eth0`. To get the eudev names, add `net.ifnames=1` to the kernel command line.

### WiFi connection

Install `wpa_supplicant`, and `dhcpcd` from the [overlay](#ports). Then save the network, typing the passphrase when it waits for it:

```shell
$ sudo -v && wpa_passphrase "SSID" | grep -v "#psk" | sudo tee -a /etc/wpa_supplicant.conf > /dev/null
```

Set `DEV=wlan0` in `/etc/rc.d/wpa_supplicant`, because it only looks for `wlp...` names. To keep `dhcpcd` away from the cable, add this to `/etc/dhcpcd/dhcpcd.conf`:

```
allowinterfaces wlan0
```

Start it with `sudo /etc/rc.d/wlan start`, or put `wlan` in `SERVICES` to connect at boot. If the cable and the WiFi are on the same network, use only one of them: replace `net` with `wlan`.

### zram

With 512 MB of RAM and a slow SSD, compressed swap in RAM helps when building ports. [etc/rc.d/zram](etc/rc.d/zram) sets up 256 MB, using the limited zram interface of the 3.2 kernel:

```shell
$ sudo install -m 755 etc/rc.d/zram /etc/rc.d/zram
```

Add it to `SERVICES` in [/etc/rc.conf](etc/rc.conf). `sysklogd` is not in the list because `SYSLOG` already starts it:

```
SYSLOG=sysklogd
SERVICES=(zram lo net crond dropbear alsa)
```

### syslogd at 100% CPU

`syslogd` reads the kernel messages from `/dev/kmsg`, which can only be read since Linux 3.5. With this kernel every `read()` fails with `EINVAL` and syslogd retries forever, using all the CPU.

Turn off kernel logging with `-K` in `/etc/rc.d/sysklogd`:

```shell
$ sudo sed -i 's/^OPTS=-ss$/OPTS="-ss -K"/' /etc/rc.d/sysklogd
$ sudo /etc/rc.d/sysklogd restart
```

Kernel messages are still in `dmesg`. Not saving them to `/var/log` also means fewer writes to the small SSD.

`pkgadd` replaces the files in `/etc/rc.d` on upgrades. To keep the change, add this at the end of `/etc/pkgadd.conf`:

```
UPGRADE ^etc/rc\.d/sysklogd$ NO
```

### Xorg

Xorg works on the framebuffer (`fbdev`), without graphics acceleration. The `modesetting` driver doesn't work with this kernel. Install it with the `mesa` port from the [overlay](#ports), which doesn't need `llvm`:

```shell
$ sudo prt-get depinst xorg xorg-xf86-video-fbdev xorg-xf86-input-evdev xterm
```

Copy [10-efikamx.conf](etc/X11/xorg.conf.d/10-efikamx.conf). It selects `/dev/fb0` and uses `evdev` for the keyboard and the mouse, because the 3.2 kernel lacks some of the calls that `libinput` uses:

```shell
$ sudo install -D -m 644 etc/X11/xorg.conf.d/10-efikamx.conf /etc/X11/xorg.conf.d/10-efikamx.conf
```

The keyboard layout is Spanish. For another one, change `XkbLayout` in that file.

Create `~/.xinitrc` with the program to start, here a terminal, and run `startx`:

```shell
#!/bin/sh
exec xterm
```

Two errors in `/var/log/Xorg.0.log` are harmless: `FBIOPUTCMAP`, and `dbus-core: error connecting to system bus` when `dbus` is not running.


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

The device uses a shorter set of these flags, see [/etc/pkgmk.conf](etc/pkgmk.conf).


## Known issues

- **No image on HDMI, external USB ports or WiFi not detected, or `bash` failing at random with `xmalloc: cannot allocate`:** seen with `linux-efikamx` 3.2.23-1. Fixed in 3.2.23-3.
- **`Failed to request Firmware`** when bringing up `wlan0`: install `eudev-extras` and `linux-firmware`, see [Network and WiFi firmware](#network-and-wifi-firmware).
- **Kernel panic in `perf_pmu_register`** at boot: seen with a 3.2.23 build. The config in the overlay has `CONFIG_PERF_EVENTS` disabled.
- **`disagrees about version of symbol`** when loading `m25p80` or `imx_sdma`: the modules in `/lib/modules` come from a different build than the running `uImage`. Install both from the same package.
- **`dhcpcd` hangs, or stops with `cannot get entropy for arc4random`, `bpf_open: Protocol not available` or `if_addaddress: Invalid argument`:** the 3.2 kernel lacks several things that current versions expect. Use the `dhcpcd` port from the [overlay](#ports), 10.5.3-3 or later.
- **`unable to open in-memory file: Function not implemented`** when setting the font and keymap: the kernel has no `memfd_create()`. The boot continues.
