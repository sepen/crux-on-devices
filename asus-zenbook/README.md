# CRUX on Asus ZenBook 14 UX425EA

<img src="this-device.png" width="400" />


## Table of contents
- [About this device](#about-this-device)
- [Specification](#specification)
- [Installation](#installation)
- [BIOS](#bios)
- [Wi-Fi](#wi-fi)
- [Audio](#audio)
- [Desktop](#desktop)


### About this device

The **Asus ZenBook 14 UX425EA** is a thin 14" ultrabook built around **11th Gen Intel Tiger Lake** (Core i5/i7, Iris Xe graphics). It ships with soldered LPDDR4X memory, a fast NVMe SSD, Wi-Fi 6, and two Thunderbolt 4 ports in a ~1.2 kg chassis.


### Specification

Asus ZenBook 14 UX425EA (11th Gen Intel, Tiger Lake)

* **Processor:** Intel Core i7-1165G7 (4 cores, 8 threads @ 2.80 GHz, up to 4.7 GHz, Tiger Lake-UP3)
* **Chipset:** Intel Tiger Lake UP3 platform (integrated PCH)
* **Memory:** 16 GB LPDDR4X (soldered; not user-upgradeable)
* **Graphics:** Intel Iris Xe Graphics G7 96EUs (`i915` / `iris`, modesetting + Glamor)
* **Display:** 14" FHD (1920×1080) IPS, 400 nits, anti-glare
* **Storage:** 512 GB NVMe PCIe SSD
* **Touchpad:** Elan I2C HID with NumberPad 2.0
* **Optical:** —
* **Ethernet:** —
* **Wi-Fi:** Wi-Fi 6 (802.11ax), Intel AX201 (`iwlmvm`)
* **Bluetooth:** 5.0
* **Audio:** Stereo speakers, Intel HD Audio + Realtek codec (`snd_hda_intel`); no 3.5 mm headphone jack
* **FireWire:** —
* **Ports:** 2× Thunderbolt 4 / USB-C (DisplayPort, power delivery), 1× USB 3.2 Type-A, 1× HDMI 2.0b, microSD card reader
* **Power:** 65 W USB-C adapter, 67 Wh battery
* **Dimensions:** 304 × 203 × 13.9 mm, ~1.2 kg
* **BIOS support page:** [UX425EA downloads](https://www.asus.com/supportonly/ux425ea/helpdesk_bios/)


## Installation

After partitioning the NVMe drive, install from a **CRUX 3.8** x86_64 ISO on a USB stick. Select packages from **core**, **opt**, and **xorg**, plus **grub2-efi**, **efivar**, and **efibootmgr** for UEFI boot. Add **wireless-tools**, **wpa_supplicant**, and firmware packages as needed for Wi-Fi.


### Packages

Select all packages from core, opt and xorg and grub2-efi as the bootloader.

Wait until installation finishes.


### Kernel

Uncompress and prepare kernel sources:

```shell
# cd /usr/src
# tar xf linux-6.12.23.tar.xz
# ln -s linux-6.12.23 linux
```

Copy kernel config file [config-6.12.23](boot/config-6.12.23):

```shell
# wget https://raw.githubusercontent.com/sepen/crux-on-devices/main/asus-zenbook/boot/config-6.12.23
# mv config-6.12.23 /usr/src/linux-6.12.23/.config
```

Build the kernel:

```shell
# cd /usr/src/linux-6.12.23
# make
```

Install kernel files:

```shell
# cd /usr/src/linux-6.12.23
# make modules_install
# cp arch/x86_64/boot/bzImage /boot/vmlinuz-6.12.23
# cp .config /boot/config-6.12.23
# cp System.map /boot/System.map-6.12.23
```

Notable options in [config-6.12.23](boot/config-6.12.23) for this laptop:

* `CONFIG_DRM_I915=m` — Intel Iris Xe graphics
* `CONFIG_IWLWIFI=m` / `CONFIG_IWLMVM=m` — Intel AX201 Wi-Fi
* `CONFIG_SND_HDA_INTEL=m` — onboard audio
* `CONFIG_I2C_DESIGNWARE_PLATFORM=y` — I2C touchpad
* `CONFIG_HID_ASUS=y` — Asus laptop extras (keyboard/backlight, etc.)


### Bootloader

Make symlinks using generic names so that the bootloader auto-discovers the config:

```shell
# cd /boot
# ln -s vmlinuz-6.12.23 vmlinuz
# ln -s config-6.12.23 config
# ln -s System.map-6.12.23 System.map
```

Create grub config file and install the bootloader:

```shell
# mkdir /boot/grub
# grub-mkconfig -o /boot/grub/grub.cfg
# grub-install
```


## BIOS

Download images from the [Asus UX425EA support page](https://www.asus.com/supportonly/ux425ea/helpdesk_bios/).

This unit was updated from **BIOS 309** (August 2021) to **BIOS 320** (May 2025) using **ASUS EZ Flash** from the firmware setup utility (Advanced → ASUS EZ Flash Utility, select the file from a FAT32 USB stick).



## Wi-Fi

The **Intel AX201** uses **`iwlmvm`**. Kernel modules are enabled in [config-6.12.23](boot/config-6.12.23). Install firmware and user-space tools:

```shell
$ sudo prt-get depinst linux-firmware-i915 iwlwifi-firmware wpa_supplicant wireless-tools
```

Typical `wpa_supplicant` setup:

```shell
$ sudo wpa_passphrase "SSID" "passphrase" > /etc/wpa_supplicant.conf
$ sudo chmod 600 /etc/wpa_supplicant.conf
$ sudo wpa_supplicant -B -i wlan0 -c /etc/wpa_supplicant.conf
$ sudo dhcpcd wlan0
```


## Audio

Playback works through **`snd_hda_intel`** with the Realtek HDA codec (module `snd-hda-codec-realtek` in [config-6.12.23](boot/config-6.12.23)).

```shell
$ sudo modprobe snd_hda_intel
$ aplay -l
$ alsamixer
```

HDMI audio via **`snd-hda-codec-hdmi`** is also enabled for external displays.


## Desktop

### Xorg

Use the **modesetting** DDX with **Glamor** acceleration (see [GPU](#gpu) above). The built-in panel runs at native **1920×1080** without extra modelines.

### GPU

Tiger Lake Iris Xe needs a recent **Mesa** stack with the **iris** Gallium driver. The stock `xorg/mesa` port only builds `iris` (and `crocus`) when `mesa-libclc` is installed, so use the [`mesa`](https://github.com/sepen/crux-ports-sepen/tree/main/mesa) port from the [sepen](https://github.com/sepen/crux-ports-sepen) overlay instead. It is the same Pkgfile as `xorg/mesa`, with `iris` always added to the Gallium drivers:

```diff
-        -D gallium-drivers=${PKGMK_MESA_GALLIUM}nouveau,r300,r600,radeonsi,svga,virgl,i915 \
+        -D gallium-drivers=${PKGMK_MESA_GALLIUM}nouveau,r300,r600,radeonsi,svga,virgl,i915,iris \
```

Add the overlay, put `sepen` before `xorg` in `/etc/prt-get.conf` so its `mesa` wins, build it, and copy the Xorg snippet from this repo:

```shell
$ sudo wget -P /etc/ports https://raw.githubusercontent.com/sepen/crux-ports-sepen/main/sepen.httpup
$ sudo ports -u sepen
$ sudo sed -i '/^prtdir \/usr\/ports\/xorg/i prtdir /usr/ports/sepen' /etc/prt-get.conf
$ prt-get path mesa
/usr/ports/sepen/mesa
$ sudo prt-get depinst mesa || sudo prt-get update -fr mesa
$ sudo mkdir -p /etc/X11/xorg.conf.d
$ sudo cp etc/X11/xorg.conf.d/20-intel.conf /etc/X11/xorg.conf.d/
```

Reference [20-intel.conf](etc/X11/xorg.conf.d/20-intel.conf):

```shell
$ sudo tee /etc/X11/xorg.conf.d/20-intel.conf > /dev/null << 'EOF'
Section "Device"
    Identifier "Intel Graphics"
    Driver "modesetting"
    Option "AccelMethod" "glamor"
    Option "DRI" "3"
EndSection

Section "Module"
    Load "glx"
EndSection
EOF
```

### GLX / DRI troubleshooting

If Xorg logs show errors loading `/usr/lib/dri/i965_dri.so` or `swrast_dri.so` and **GLX fails to start**, check that Mesa actually installed its DRI drivers:

```shell
$ ls /usr/lib/dri/iris_dri.so
$ pkginfo -o iris_dri.so
```

Steps that fixed this on the ZenBook:

1. Install **`libva-intel-driver`** from [contrib](https://crux.nu/portstree/index.html?a=contrib&q=libva-intel-driver) for VA-API / legacy DRI paths.
2. **Rebuild `mesa` from the sepen overlay** (see [GPU](#gpu)) so `/usr/lib/dri/iris_dri.so` (and related blobs) are present:

```shell
$ sudo prt-get update -fr mesa
```

After a rebuild, restart X and confirm DRI is active:

```shell
$ grep -E 'iris|DRI2|AIGLX' /var/log/Xorg.0.log
$ glxinfo | grep -i 'OpenGL renderer'
```


### Touchpad

The **Elan I2C HID** clickpad (with **NumberPad 2.0**) is on the **I2C DesignWare** bus. Enable platform support in the kernel (`Device Drivers` → `I2C support` → `DesignWare Platform`):

* built-in: `CONFIG_I2C_DESIGNWARE_PLATFORM=y` (as in [config-6.12.23](boot/config-6.12.23))

Install **libinput** and drop in the touchpad snippet:

```shell
$ sudo prt-get depinst xorg-xf86-input-libinput
$ sudo cp etc/X11/xorg.conf.d/30-touchpad.conf /etc/X11/xorg.conf.d/
```

Or create [/etc/X11/xorg.conf.d/30-touchpad.conf](etc/X11/xorg.conf.d/30-touchpad.conf) manually:

```shell
$ sudo tee /etc/X11/xorg.conf.d/30-touchpad.conf > /dev/null << 'EOF'
Section "InputClass"
    Identifier "touchpad"
    MatchIsTouchpad "on"
    Driver "libinput"

    # Enable tapping
    Option "Tapping" "on"
    Option "TappingButtonMap" "lmr"

    # Multi-touch gestures
    Option "ScrollMethod" "twofinger"
    Option "NaturalScrolling" "on"

    # Cursor speed
    Option "AccelSpeed" "0"

    # Disable touchpad while typing (optional)
    Option "DisableWhileTyping" "on"
EndSection
EOF
```

### Xterm/UXTerm

- [~/.Xresources](home/sepen/.Xresources)

### GTK

- [~/.gtkrc-2.0](home/sepen/.gtkrc-2.0)
- [~/.config/gtk-3.0/settings.ini](home/sepen/.config/gtk-3.0/settings.ini).

### Firefox / ALSA

ALSA support was dropped in Firefox 52+. To keep ALSA and avoid PulseAudio:

```shell
$ sudo prt-get depinst apulse
$ apulse firefox
```
