# CRUX on A5X Max TVBox

<img src="this-device.jpg" width="400" />


## Table of contents
- [About this device](#about-this-device)
- [Specification](#specification)
- [Installation](#installation)


### About this device

I bought this tvbox in 2023 from a well-known second-hand buying/selling app. The price paid was €15. The idea that caught my attention was that it was an arm64 device and had 4GB of RAM. A priori interesting, compared to my rpi3b with only 1G.


### Specification

* SoC: RK3318 Quad-Core 64bit Cortex-A53
* GPU: Penta-Core Mali-450 Up to 750Mhz+
* RAM: 4GB LPDDR3 SDRAM
* Storage: eMMC 32GB
* Power Supply: DC 5V/2A
* Card reader: SD cards
* LAN Ethernet: 10/100 standard RJ-45
* Wireless: WiFi 2.4G and Bluetooth, Built in Antenna(WiFi 2.4G /5G for Option)
* HDMI: HDMI 2.0a for 4k@60Hz

## Installation

Follow guides here by using armbian multitool:
* https://www.hyperhdr.eu/2022/01/tv-box-mania-i-part-x88-pro-10.html
* https://forum.armbian.com/topic/26978-csc-armbian-for-rk3318rk3328-tv-box-boards/

Steps:
1. Create Android firmware backup
   * Download and extract Multitool image
      ```shell
      $ curl -O https://users.armbian.com/jock/rk3318/multitool.img.xz
      $ unxz multitool.img.xz
      ```
   * Create multitool SD card (burn the image with Balena Etcher on macOS or just dd'ing on Linux)
   * Boot from multitool SD card
   * Select "Backup firmware"
   * Wait until backup is created and shutdown

> NOTE: At this point we can use investigate multitool SD card by selecting "Drop to Bash shell" in the Multitool menu
> Multitool is based on debian 10.13 but binaries are armhf
> Kernel 4.19.149 aarch64
> 4GB detected
> ARMv8 Processor rev 4 (v8l) in /proc/cpuinfo (Rockchip RK3318 BOX)
> no /proc/config.gz
> Contents of mmcblk0p1
>  - LICENSE files, backups, bsp dir, etc.
> Contents of mmcblk0p2
>  - extlinux dir with extlinux.conf 
```
LABEL Multitool 
  LINUX /kernel.img
  FDT /rk3318-box.dtb
  APPEND boot=UUID=E2B5-C028 root=PARTUUID=7379cc53-03 rootwait console=ttyS2,115200 verbose=1 consoleblank=0
```
>  - kernel.img
>  - rk3318-box.dtb
> Contents of mmcblk0p3

2. Copy backup file created to a safe place
3. Erase eMMC
   * Boot from multitool SD card
   * Select "Erase flash" to erasing eMMC device
   * Shutdown
4. Installing Linux
   * At this point we can just follow Armbian guidelines and tried first with Armbian
     ```
     $ curl -O https://users.armbian.com/jock/rk3318/Armbian_23.08.0-trunk_Rk3318-box_bookworm_edge_6.3.13_minimal.img.xz
     $ unxz Armbian_23.08.0-trunk_Rk3318-box_bookworm_edge_6.3.13_minimal.img.xz
     ```
    * Con la multitool base podemos montarnos una crux-arm
      * descargamos el tarball de arm64 de crux-arm-rootfs
      * pillamos la multitool SD card y la primera particion (NTF) la reformateamos como EXT4
      * descomprimimos el tarball de crux-arm a la particion
      * montamos la particion que tiene el extlinux.conf y editamos para que root=/dev/mmcblk0p1
      * la tercera particion la que tiene el squashfs nos la podemos cepillar y dejar ahi cosas extras (p.ej. un backup de ficheros de arranque etc.)
      * con esto chuta sin problemas pero no tenemos wifi
        
    * Interesting reading https://dietpi.com/forum/t/dietpi-on-rk3328-rk3318-tvbox/15587/7 this covers how to use DietPi on rk3328 but could be useful to create our own SD card image for CRUX-ARM arm64


    CRUX-ARM

    * date --set
    * Add user
    * visudo
    * pkgmk.conf
      ```
      $ ./arminfo.sh
      HOSTNAME   a5xmax-tvbox
      MODEL      unknown
      FEATURES   fp asimd evtstrm aes pmull sha1 sha2 crc32 cpuid
      MACHTYPE   aarch64-unknown-linux-gnu
      CFLAGS     -march=armv8-a+crypto+crc -mabi=lp64 -mtune=cortex-a53
      MAKEFLAGS  -j4
      ```
    * fstab
    * rc.conf
    * rc.d/net
    * /var/swap
    * 
