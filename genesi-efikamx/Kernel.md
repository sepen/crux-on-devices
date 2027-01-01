# Kernel

The device runs **6.12.123** from [sepen/linux-6.x-efikamx](https://github.com/sepen/linux-6.x-efikamx). The older 3.2.102 still works and is kept [as a fallback](#linux-32).


## Linux 6.12

The [v6.12.123-20261231](https://github.com/sepen/linux-6.x-efikamx/releases/tag/v6.12.123-20261231) release is the stable kernel plus a device tree for the Smarttop, based on the one that Matt Sealey posted in 2012, and some driver changes for USB, Ethernet, the clock and HDMI.

| Hardware | State |
| :------- | :---- |
| SSD, SD card, clock, LEDs | works |
| Power button | hold it to turn the machine off |
| External USB, Ethernet, WiFi | works |
| HDMI | console and Xorg at 32 bpp, up to 133 MHz of pixel clock |
| Audio | speaker and headphone jack, recording not tested |
| GPU (Z430) | `msm` driver, see [Xorg.md](Xorg.md#gpu) |
| Bluetooth, HDMI audio | not supported |

It also has modules for firewall and NAT (`nftables` and `iptables`), bonding, bridges, VLANs, WireGuard, TUN/TAP, FAT and exFAT. IPv6 is disabled, so use `table ip` in `nftables`, not `table inet`.

### Install

Use the `linux-efikamx` port from the [overlay](README.md#ports). It builds with the default compiler of CRUX:

```shell
$ sudo prt-get depinst linux-efikamx
$ sudo ln -sfn uImage-6.12.123-efikamx /boot/uImage
```

U-Boot knows nothing about device trees, so the port appends it to the kernel inside `uImage`. `boot.scr` doesn't change.

### Keep a backup kernel

`pkgadd -u` removes the kernel of the previous package. Copy it first:

```shell
$ sudo cp /boot/uImage-6.12.123-efikamx /boot/uImage.backup
```

Disk, USB and network drivers are built in, so the copy boots and connects without its modules. See [U-Boot.md](U-Boot.md#boot-from-a-kernel-backup) for how to start it.

### Messages that can be ignored

- `spi_imx 70010000.spi: error -ENODEV: can't get the TX DMA channel!`: the driver works without DMA.
- `Direct firmware load for regulatory.db failed`: the WiFi works without it.


## Linux 3.2

**3.2.102** comes from [sepen/linux-3.x-efikamx](https://github.com/sepen/linux-3.x-efikamx), a fork of [genesi/linux-testing](https://github.com/genesi/linux-testing) with these changes:

- HDMI console, with the display drivers from Genesi's `ipukms-testing` branch ([PR 1](https://github.com/sepen/linux-3.x-efikamx/pull/1))
- PIE programs such as `bash` no longer fail at random when they start ([PR 2](https://github.com/sepen/linux-3.x-efikamx/pull/2))
- It builds with current versions of perl and the host tools ([PR 3](https://github.com/sepen/linux-3.x-efikamx/pull/3))
- Onboard audio ([PR 4](https://github.com/sepen/linux-3.x-efikamx/pull/4))
- The fixes of the last stable 3.2 kernel, from 3.2.23 to 3.2.102 ([PR 7](https://github.com/sepen/linux-3.x-efikamx/pull/7))

The overlay has the [last version of the port](https://github.com/crux-arm/crux-ports-efikamx-arm/tree/8ff66e8/linux-efikamx) for this kernel in its history. It needs GCC 4.8, also in the overlay. Install it before building the port:

```shell
$ sudo prt-get depinst gcc48-binutils gcc48 eudev-extras u-boot-tools
```

Xorg needs the `fbdev` driver with this kernel, and [another 10-efikamx.conf](https://github.com/sepen/crux-on-devices/blob/73338b6/genesi-efikamx/etc/X11/xorg.conf.d/10-efikamx.conf).

### syslogd at 100% CPU

`syslogd` reads the kernel messages from `/dev/kmsg`, which can only be read since Linux 3.5. With 3.2 every `read()` fails with `EINVAL` and syslogd retries forever.

Turn off kernel logging with `-K` in `/etc/rc.d/sysklogd`. Kernel messages are still in `dmesg`:

```shell
$ sudo sed -i 's/^OPTS=-ss$/OPTS="-ss -K"/' /etc/rc.d/sysklogd
$ sudo /etc/rc.d/sysklogd restart
```

`pkgadd` replaces the files in `/etc/rc.d` on upgrades. To keep the change, add this at the end of `/etc/pkgadd.conf`:

```
UPGRADE ^etc/rc\.d/sysklogd$ NO
```

### Known issues

- **No image on HDMI, external USB ports or WiFi not detected, or `bash` failing at random with `xmalloc: cannot allocate`:** seen with `linux-efikamx` 3.2.23-1. Fixed in 3.2.23-3.
- **`Failed to request Firmware`** when bringing up `wlan0`: this kernel asks udev for the firmware and eudev no longer loads it. Install `eudev-extras` and `linux-firmware`.
- **Kernel panic in `perf_pmu_register`** at boot: seen with a 3.2.23 build. The config of the port has `CONFIG_PERF_EVENTS` disabled.
- **`disagrees about version of symbol`** when loading `m25p80` or `imx_sdma`: the modules in `/lib/modules` come from a different build than the running `uImage`. Install both from the same package.
- **`dhcpcd` hangs, or stops with `cannot get entropy for arc4random`, `bpf_open: Protocol not available` or `if_addaddress: Invalid argument`:** use the `dhcpcd` port from the overlay, 10.5.3-3 or later.
- **`unable to open in-memory file: Function not implemented`** when setting the font and keymap: the kernel has no `memfd_create()`. The boot continues.
