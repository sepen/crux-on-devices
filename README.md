# CRUX On Devices

A personal hardware collection where I experiment with CRUX, installing it on each machine and pushing it as far as the platform allows.

The goal is a setup that runs decently and stays pretty stable; that is not always the newest release. Some devices have several viable versions, where an older rootfs can make a better desktop, or a particular kernel trades freshness for driver support and performance.

| DEVICE | ARCH | CPU | KERNEL | ROOTFS | OVERLAY |
| :----- | :--- | :-- | :----- | :- | :---- |
| [a5x-max-tvbox](a5x-max-tvbox) | armv8 | RK3318 Cortex-A53 | - | 3.8-arm64 | |
| [acer-aspire-one](acer-aspire-one) | i686 | Intel Atom N270 @ 1.66 GHz | 4.19.112 | 3.8-i686 | |
| [airis-kira-n7000](airis-kira-n7000) | armv6 | InfoTM IMAPX200 ARM1136 | 2.6.32.9 | 3.8-armhf | [imapx200-arm](https://github.com/sepen/crux-ports-imapx200-arm) |
| [asus-zenbook](asus-zenbook) | x86_64 | Intel Core i7-1165G7 | 6.12.23 | 3.8 | |
| [compaq-armada-e500](compaq-armada-e500) | i686 | Intel Pentium III @ 700 MHz | 4.19.112 | 3.5-i686 | [crux-i686](https://github.com/sepen/crux-ports-i686) |
| [genesi-efikamx](genesi-efikamx) | armv7 | i.MX51 Cortex-A8 @ 800 MHz | 3.2.23 | 3.8-armhf | [efikamx-arm](https://github.com/crux-arm/crux-ports-efikamx-arm) |
| [hp-jornada-720](hp-jornada-720) | armv4 | StrongARM SA1110 @ 206 MHz | - | - | |
| [imac20](imac20) | x86_64 | Intel Core 2 Duo E8335 @ 2.66 GHz | 6.12.23 | 3.8 | |
| [intel-nuc8i3beh](intel-nuc8i3beh) | x86_64 | Intel Core i3-8109U | 6.1.22 | 3.7 | |
| [miyoo-powkiddy-v90](miyoo-powkiddy-v90) | armv5 | Allwinner F1C100S ARM926EJ-S | - | - | |
| [odroid-xu4](odroid-xu4) | armv7 | Samsung Exynos 5422 (A15+A7) | 5.4.167 | 3.8-armhf | [odroidxu4-arm](https://github.com/crux-arm/crux-ports-odroidxu4-arm) |
| [raspberrypi-3b](raspberrypi-3b) | armv8 | BCM2837B0 Cortex-A53 @ 1.2 GHz | - | 3.8-arm64 | [raspberrypi3-arm64](https://github.com/crux-arm/crux-ports-raspberrypi3-arm64) |
| [toshiba-satellite-230cx](toshiba-satellite-230cx) | i586 | Pentium MMX @ 133 MHz | 2.6.35.7 | 2.6-i586 | |
| [via-epia-pd](via-epia-pd) | i586 | VIA C3 Nehemiah @ 1 GHz | - | 3.8-i686 | |
