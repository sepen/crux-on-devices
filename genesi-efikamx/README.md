# CRUX on Genesi Efika MX

<img src="this-device.jpg" width="400" />


## Table of contents
- [About this device](#about-this-device)
- [Specifications](#specifications)
- [Installation](#installation)
- [System](#system)
- [Ports](#ports)

More details in:
- [Kernel.md](Kernel.md): what works with Linux 6.12, how to install it, and the older 3.2
- [Xorg.md](Xorg.md): configuration, resolutions and the GPU
- [U-Boot.md](U-Boot.md): the serial console, the U-Boot prompt and how to boot a backup kernel


## About this device

This device was a donation from Genesi to CRUX-ARM.


## Specifications

- Model: Genesi Efika MX Smarttop
- CPU: Freescale i.MX51 rev 3.0 (ARM Cortex-A8, single core) @ 800 MHz
- GPU: AMD Z430 (3D, `msm`) and Z160 (2D, no driver)
- RAM: 512 MB
- Storage: SanDisk pSSD-P2 8 GB on the PATA bus (`pata_imx`, `/dev/sda`), SD card slot (`sdhci-esdhc-imx51`, `/dev/mmcblk0`)
- Ethernet: 10/100 Mbps, ASIX AX88772 connected over USB (`asix`)
- WiFi: 802.11n, Ralink `13d3:3273` connected over USB (`rt2800usb`)
- Video: HDMI, SII9022 transmitter (`imx-drm`, `sii902x`)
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

Then install the [kernel](Kernel.md#install) and generate `boot.scr`. The `u-boot-tools` port installs `/boot/boot.script`, the source of `boot.scr`, and `update-uboot` to compile it:

```shell
# cd /boot
# ln -sf uImage-6.12.123-efikamx uImage
# vi boot.script
# update-uboot /boot
```

The `boot.script` from the port only sets `console=tty1`. [The one on this device](boot/boot.script) also sends the boot messages to the serial port:

```
setenv bootargs console=tty1 console=ttymxc0,115200 root=/dev/sda2 rootwait rw earlyprintk;
```

Other configuration files from this device: [/etc/fstab](etc/fstab), [/etc/rc.conf](etc/rc.conf), [/etc/pkgmk.conf](etc/pkgmk.conf) and [/etc/prt-get.conf](etc/prt-get.conf).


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

### Audio

The internal speaker and the headphone jack work, and the speaker goes silent when headphones are plugged in. The line output, which feeds the speaker, starts muted. Install `alsa-utils`, unmute it and save the volume:

```shell
$ amixer sset Lineout unmute
$ sudo alsactl store
```

Add `alsa` to `SERVICES` in `/etc/rc.conf` to restore the volume at boot.

### Network names

The `eudev-extras` port from the [overlay](#ports), a dependency of `linux-efikamx`, keeps the names `eth0` and `wlan0`. Without it, eudev 3.2.15 renames USB network cards after their MAC address (`enx...`) and `/etc/rc.d/net` can't find `eth0`. To get the eudev names, add `net.ifnames=1` to the kernel command line.

### WiFi

Install `linux-firmware`, which has the firmware (`rt2870.bin`), `wpa_supplicant`, and `dhcpcd` from the [overlay](#ports). Then save the network, typing the passphrase when it waits for it:

```shell
$ sudo -v && wpa_passphrase "SSID" | grep -v "#psk" | sudo tee -a /etc/wpa_supplicant.conf > /dev/null
```

Set `DEV=wlan0` in `/etc/rc.d/wpa_supplicant`, because it only looks for `wlp...` names. To keep `dhcpcd` away from the cable, add this to `/etc/dhcpcd/dhcpcd.conf`:

```
allowinterfaces wlan0
```

Start it with `sudo /etc/rc.d/wlan start`, or put `wlan` in `SERVICES` to connect at boot. If the cable and the WiFi are on the same network, use only one of them: replace `net` with `wlan`.

### Web server

`nginx` serves static pages from `/var/www/html`, behind a firewall. Change the first `root` in `/etc/nginx/nginx.conf`:

```
root   /var/www/html;
```

The rules of the `nftables` port only let SSH in. Open the web ports in `/etc/nftables.nft`:

```
tcp dport { 22, 80, 443 } accept
```

Add `nftables` before `net`, and `nginx`, to `SERVICES` in [/etc/rc.conf](etc/rc.conf).

### zram

With 512 MB of RAM and a slow SSD, compressed swap in RAM helps when building ports. [etc/rc.d/zram](etc/rc.d/zram) sets up 256 MB:

```shell
$ sudo install -m 755 etc/rc.d/zram /etc/rc.d/zram
```

Add it to `SERVICES` in [/etc/rc.conf](etc/rc.conf). `sysklogd` is not in the list because `SYSLOG` already starts it:

```
SYSLOG=sysklogd
SERVICES=(zram lo nftables net crond dropbear nginx alsa)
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

The device uses a shorter set of these flags, see [/etc/pkgmk.conf](etc/pkgmk.conf).
