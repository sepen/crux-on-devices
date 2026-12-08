# Hardware reference (Kirbian)

Raw output captured on the device. Most of it comes from Kirbian 18 (Debian
armhf with the vendor 2.6.32.9 kernel), the system that boots out of the box
after flashing; the `/dev` and `ra0` sections compare it with CRUX. They are
kept as a reference for kernel configs, udev rules and device nodes.

- [Kirbian](#kirbian): dmesg, cpuinfo, lsusb, lshw, cmdline, partitions
- [/dev: Kirbian vs CRUX](#dev-kirbian-vs-crux)
- [Wi-Fi interface ra0: Kirbian vs CRUX](#wi-fi-interface-ra0-kirbian-vs-crux)


## Kirbian

### dmesg

```
airis@kirbian ~ $ sudo dmesg
[    0.000000] Linux version 2.6.32.9 (root@x64Router) (gcc version 4.5.4 20110526 (prerelease) (Linaro GCC 4.5-2011.06-0) ) #1 Tue Feb 12 02:09:38 CET 2013
[    0.000000] CPU: ARMv6-compatible processor [4117b365] revision 5 (ARMv6TEJ), cr=00c5387f
[    0.000000] CPU: VIPT nonaliasing data cache, VIPT nonaliasing instruction cache
[    0.000000] Machine: IMAPX200
[    0.000000] Ignoring unrecognised tag 0x00000000
[    0.000000] Ignoring unrecognised tag 0x54410008
[    0.000000] Memory policy: ECC disabled, Data cache writeback
[    0.000000] On node 0 totalpages: 65536
[    0.000000] free_area_init_node: node 0, pgdat c04c7fc4, node_mem_map c0514000
[    0.000000]   Normal zone: 512 pages used for memmap
[    0.000000]   Normal zone: 0 pages reserved
[    0.000000]   Normal zone: 65024 pages, LIFO batch:15
[    0.000000] CPU IMAPX200 (id 0x13ab2000)
[    0.000000] IMAP Clocks, (c) 2009 Infotm Micro Electronics
[    0.000000] IMAPX200: PLL CLOCKS, APLL 1584.000 MHz, DPLL 1056.000 MHz, EPLL 432.000 MHz
[    0.000000] IMAPX200: CPU_CLK 792.000 MHz, HCLK 132.000 MHz, PCLK 66.000 MHz
[    0.000000] iMAPx200: 8388608 bytes SDRAM reserved for memalloc at 0x4071c000
[    0.000000] IMAP Power Management, Copyright 2010 Infotm
[    0.000000] Built 1 zonelists in Zone order, mobility grouping off.  Total pages: 65024
[    0.000000] Kernel command line: mem=256M root=/dev/mmcblk0p2
[    0.000000] PID hash table entries: 1024 (order: 0, 4096 bytes)
[    0.000000] Dentry cache hash table entries: 32768 (order: 5, 131072 bytes)
[    0.000000] Inode-cache hash table entries: 16384 (order: 4, 65536 bytes)
[    0.000000] Memory: 256MB = 256MB total
[    0.000000] Memory: 246272KB available (4440K code, 492K data, 128K init, 0K highmem)
[    0.000000] SLUB: Genslabs=11, HWalign=32, Order=0-3, MinObjects=0, CPUs=1, Nodes=1
[    0.000000] Hierarchical RCU implementation.
[    0.000000] NR_IRQS:128
[    0.000000] Console: colour dummy device 80x30
[    0.000000] console [tty0] enabled
[    0.000000] Calibrating delay loop... 791.34 BogoMIPS (lpj=1978368)
[    0.110000] Mount-cache hash table entries: 512
[    0.110000] CPU: Testing write buffer coherency: ok
[    0.110000] NET: Registered protocol family 16
[    0.130000] imapx200: Initialising architecture
[    0.135000] leaving imap_arch_init
[    0.135000] imapx200_dma_init: Registering DMA channels: ok!
[    0.170000] bio: create slab <bio-0> at 0
[    0.170000] SCSI subsystem initialized
[    0.175000] usbcore: registered new interface driver usbfs
[    0.175000] usbcore: registered new interface driver hub
[    0.175000] usbcore: registered new device driver usb
[    0.175000] <6>imapx200_iic0 imapx200_iic0: i2c-1: IMAPX200 I2C adapter
[    0.175000] <6>imapx200_iic1 imapx200_iic1: i2c-2: IMAPX200 I2C adapter
[    0.180000] cfg80211: Calling CRDA to update world regulatory domain
[    0.185000] NET: Registered protocol family 2
[    0.185000] IP route cache hash table entries: 2048 (order: 1, 8192 bytes)
[    0.185000] TCP established hash table entries: 8192 (order: 4, 65536 bytes)
[    0.185000] TCP bind hash table entries: 8192 (order: 3, 32768 bytes)
[    0.185000] TCP: Hash tables configured (established 8192 bind 8192)
[    0.185000] TCP reno registered
[    0.185000] NET: Registered protocol family 1
[    0.190000] iMAP PWM Driver Init.
[    0.195000] ashmem: initialized
[    0.220000] ROMFS MTD (C) 2007 Red Hat, Inc.
[    0.220000] msgmni has been set to 481
[    0.225000] alg: No test for stdrng (krng)
[    0.225000] io scheduler noop registered
[    0.225000] io scheduler anticipatory registered
[    0.225000] io scheduler deadline registered
[    0.225000] io scheduler cfq registered (default)
[    0.225000] Registered led device: lcd-backlight
[    0.225000] Imap Framebuffer Driver Initialization Start!
[    0.240000] Console: switching to colour frame buffer device 100x30
[    0.245000] fb0: imapfb frame buffer device
[    0.250000] fb1: imapfb frame buffer device
[    0.255000] imap-fb, 0x0, 0x0, 0x3e
[    0.255000] Imap Framebuffer Driver Initialization OK!
[    0.290000] Serial: 8250/16550 driver, 4 ports, IRQ sharing disabled
[    0.295000] imapx200-uart.0: imapx200_serial0 at MMIO 0x20e20000 (irq = 51) is a IMAPX200
[    0.295000] imapx200-uart.1: imapx200_serial1 at MMIO 0x20e21000 (irq = 23) is a IMAPX200
[    0.300000] imapx200-uart.2: imapx200_serial2 at MMIO 0x20e22000 (irq = 13) is a IMAPX200
[    0.300000] imapx200-uart.3: imapx200_serial3 at MMIO 0x20e23000 (irq = 33) is a IMAPX200
[    0.320000] brd: module loaded
[    0.330000] loop: module loaded
[    0.330000] lolite: module loaded
[    0.335000] iMAPx200 NAND MTD Driver (c) 2009,2014 InfoTM
[    0.335000] Method: IRQ(1), DMA(1), SECC(0), DEC.RDY, CRCD++
[    0.340000] NAND ID: ec d5 84
[    0.340000] Assigned as K9GAG08U0E
[    0.340000] NAND device: Manufacturer ID: 0xec, Chip ID: 0xd5 (Samsung K9GAG08U0E)
[    0.345000] Scanning device for bad blocks
[    0.700000] iMAPx200 NAND: nr_part is 0
[    0.700000] iMAPx200 NAND: Get cmdline partitions failed, using default.
[    0.700000] Creating 8 MTD partitions on "imapx200":
[    0.705000] 0x000001800000-0x000001a00000 : "ramdisk"
[    0.710000] 0x000001a00000-0x000002000000 : "kernel"
[    0.710000] 0x000002800000-0x000012800000 : "resv"
[    0.715000] 0x000012800000-0x00001e800000 : "system"
[    0.720000] 0x00001e800000-0x00005c000000 : "userdata"
[    0.725000] 0x00005c000000-0x000060000000 : "cache"
[    0.725000] 0x000060000000-0x00007ff00000 : "Local-disk"
[    0.730000] 0x00007ff00000-0x000080000000 : "panic"
[    0.735000] imapx200_ssim0 imapx200_ssim0.0: bitbang at c85c4b08
[    0.735000] gmac-univ Ethernet Driver, V1.0
[    0.740000] eth0: gmac-univ at d0830000 IRQ 32 MAC: 00:1b:87:e0:2e:cd
[    0.745000] PPP generic driver version 2.4.2
[    0.745000] PPP MPPE Compression module registered
[    0.750000] NET: Registered protocol family 24
[    0.750000] usbmon: debugfs is not available
[    0.755000] ehci_hcd: USB 2.0 'Enhanced' Host Controller (EHCI) Driver
[    0.760000] imapx200_usbhost20 imapx200_usbhost20: Infotm Ehci Controller
[    0.760000] imapx200_usbhost20 imapx200_usbhost20: new USB bus registered, assigned bus number 1
[    0.765000] imapx200_usbhost20 imapx200_usbhost20: irq 44, io mem 0x20c81000
[    0.775000] imapx200_usbhost20 imapx200_usbhost20: USB 0.0 started, EHCI 1.00
[    0.775000] usb usb1: configuration #1 chosen from 1 choice
[    0.780000] hub 1-0:1.0: USB hub found
[    0.780000] hub 1-0:1.0: 4 ports detected
[    0.785000] ohci_hcd: USB 1.1 'Open' Host Controller (OHCI) Driver
[    0.790000] imapx200_usbhost11 imapx200_usbhost11: Infotm Ohci Controller
[    0.790000] imapx200_usbhost11 imapx200_usbhost11: new USB bus registered, assigned bus number 2
[    0.795000] imapx200_usbhost11 imapx200_usbhost11: irq 26, io mem 0x20c80000
[    0.850000] usb usb2: configuration #1 chosen from 1 choice
[    0.855000] hub 2-0:1.0: USB hub found
[    0.855000] hub 2-0:1.0: 4 ports detected
[    0.860000] usbcore: registered new interface driver cdc_wdm
[    0.865000] Initializing USB Mass Storage driver...
[    0.865000] usbcore: registered new interface driver usb-storage
[    0.870000] USB Mass Storage support registered.
[    0.870000] usbcore: registered new interface driver usbserial
[    0.875000] usbserial: USB Serial Driver core
[    0.875000] USB Serial support registered for GSM modem (1-port)
[    0.880000] usbcore: registered new interface driver option
[    0.880000] option: v0.7.2:USB Driver for GSM modems
[    0.885000] mice: PS/2 mouse device common for all mice
[    0.890000] IRQ 30/sleep: IRQF_DISABLED is not guaranteed on shared IRQs
[    0.890000] claim irq 30 OK, name sleep
[    0.895000] IRQ 30/power: IRQF_DISABLED is not guaranteed on shared IRQs
[    0.895000] claim irq 30 OK, name power
[    0.895000] Error string, N
[    0.895000] Error string, N
[    0.900000] Error string, N
[    0.900000] Error string, N
[    0.905000] Error string, N
[    0.905000] Error string, N
[    0.910000] External interrupt should not be used by calling like this.
[    0.910000] IRQ 5/hp: IRQF_DISABLED is not guaranteed on shared IRQs
[    0.915000] claim irq 5 OK, name hp
[    0.915000] input: gpio-keys as /devices/platform/gpio-keys/input/input0
[    0.920000] input: imapx200_keybd as /devices/platform/imapx200_keybd/input/input1
[    0.925000] iMAPx200 RTCv2, (c) 2009, 2014 InfoTM Microelctronics Co., Ltd
[    0.930000] imapx200_rtc imapx200_rtc: rtc core: registered imap as rtc0
[    0.940000] i2c /dev entries driver
[    0.945000] Linux video capture interface: v2.00
[    0.945000] usbcore: registered new interface driver uvcvideo
[    0.950000] USB Video Class driver (v0.1.0)
[    0.955000] External interrupt should not be used by calling like this.
[    0.955000] External interrupt should not be used by calling like this.
[    0.960000] [SDHCI0]:infoTM sdhci host driver init.
[    0.965000] [sdhci]-SDIO MAX CLOCK RATE = 86400000
[    0.965000] Registered led device: mmc0::
[    0.970000] mmc0: SDHCI controller on info_sdi0 [imapx200_sdi0.0] using ADMA
[    0.975000] wifi_switch module init
[    0.975000] Error string, N
[    0.975000] Error string, N
[    0.975000] Error string, N
[    0.980000] GPIO error, 0xffffffff.
[    0.980000] GPIO error, 0xffffffff.
[    0.985000] GPIO error, 0xffffffff.
[    0.985000] GPIO error, 0xffffffff.
[    0.985000] get wifi powers/switch pins failed.
[    0.990000] switch-wifi: probe of switch-wifi.0 failed with error -25
[    1.005000] usbcore: registered new interface driver usbhid
[    1.005000] usbhid: v2.6:USB HID core driver
[    1.015000] Advanced Linux Sound Architecture Driver Version 1.0.21.
[    1.035000] func imapx200_i2s_probe, line 538
[    1.035000] i2s clkdiv = 152, cdclkdiv = 0
[    1.035000] es8328: Audio Codec Driver v0.12
[    1.040000] asoc: es8328 <-> imapx200-i2s mapping ok
[    1.050000] ALSA device list:
[    1.055000]   #0: imapx200 (es8328)
[    1.055000] TCP cubic registered
[    1.060000] NET: Registered protocol family 17
[    1.060000] lib80211: common routines for IEEE802.11 drivers
[    1.060000] lib80211_crypt: registered algorithm 'NULL'
[    1.065000] VFP support v0.3: implementor 41 architecture 1 part 20 variant b rev 5
[    1.070000] imapx200_rtc imapx200_rtc: setting system clock to 2026-06-15 20:23:10 UTC (1781554990)
[    1.085000] mmc0: new high speed SDHC card at address aaaa
[    1.085000] mmcblk0: mmc0:aaaa SU04G 3.69 GiB
[    1.090000]  mmcblk0: p1 p2
[    1.105000] usb 1-2: new high speed USB device using imapx200_usbhost20 and address 2
[    1.235000] usb 1-2: configuration #1 chosen from 1 choice
[    1.240000] hub 1-2:1.0: USB hub found
[    1.240000] hub 1-2:1.0: 4 ports detected
[    1.355000] usb 1-3: new high speed USB device using imapx200_usbhost20 and address 3
[    1.490000] input: PS/2 Generic Mouse as /devices/kmi-pl050/serio0/input/input2
[    1.505000] usb 1-3: configuration #1 chosen from 1 choice
[    1.515000] VFS: Mounted root (ext2 filesystem) on device 179:2.
[    1.520000] Freeing init memory: 128K
[    4.955000] lol: 0 files found for disk emulation.
[    4.960000] lol: disk sectors: 0x0
[    4.960000] lol: assign files failed.
[    5.815000] rtusb init rt2870 --->
[    6.010000] lol: 0 files found for disk emulation.
[    6.015000] lol: disk sectors: 0x0
[    6.015000] lol: assign files failed.
[    6.755000] usbcore: registered new interface driver rt2870
[    7.415000] imapbl intensity updated
```

### cpuinfo

```
airis@kirbian ~ $ cat /proc/cpuinfo
Processor	: ARMv6-compatible processor rev 5 (v6l)
BogoMIPS	: 791.34
Features	: swp half thumb fastmult vfp edsp java
CPU implementer	: 0x41
CPU architecture: 6TEJ
CPU variant	: 0x1
CPU part	: 0xb36
CPU revision	: 5

Hardware	: IMAPX200
Revision	: 0000
Serial		: 0000000000000000
```

### lsusb

```
airis@kirbian ~ $ lsusb
Bus 001 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
Bus 002 Device 001: ID 1d6b:0001 Linux Foundation 1.1 root hub
Bus 001 Device 002: ID 05e3:0608 Genesys Logic, Inc. USB-2.0 4-Port HUB
Bus 001 Device 003: ID 148f:2070 Ralink Technology, Corp. RT2070 Wireless Adapter
```

### lshw

```
airis@kirbian ~ $ sudo lshw
kirbian
    description: Computer
    width: 32 bits
  *-core
       description: Motherboard
       physical id: 0
     *-memory
          description: System memory
          physical id: 0
          size: 240MiB
     *-cpu
          physical id: 1
          bus info: cpu@0
  *-network:0
       description: Ethernet interface
       physical id: 1
       logical name: eth0
       serial: 00:1b:87:e0:2e:cd
       capabilities: ethernet physical
       configuration: broadcast=yes driver=gmac-univ driverversion=1.0 link=no multicast=yes
  *-network:1
       description: Wireless interface
       physical id: 2
       logical name: ra0
       serial: 00:c7:42:10:6a:86
       capabilities: ethernet physical wireless
       configuration: broadcast=yes driver=RALINK WLAN ip=192.168.1.198 multicast=yes wireless=Ralink STA
```

### cmdline

```
airis@kirbian ~ $ cat /proc/cmdline
mem=256M root=/dev/mmcblk0p2
```

### partitions

```
airis@kirbian ~ $ cat /proc/partitions
major minor  #blocks  name

  31        0       2048 mtdblock0
  31        1       6144 mtdblock1
  31        2     262144 mtdblock2
  31        3     196608 mtdblock3
  31        4    1007616 mtdblock4
  31        5      65536 mtdblock5
  31        6     523264 mtdblock6
  31        7       1024 mtdblock7
 179        0    3872256 mmcblk0
 179        1      20480 mmcblk0p1
 179        2    1887637 mmcblk0p2
```


## /dev: Kirbian vs CRUX

### Kirbian

```
drwxr-xr-x  10 root root        3860 jun 29 13:02 .
drwxr-xr-x  24 root root        4096 jun 16 20:04 ..
crw------T   1 root root     10,  62 jun 29 13:02 ashmem
crw-rw---T+  1 root audio    14,   4 jun 29 13:02 audio
drwxr-xr-x   2 root root         760 jun 29 13:02 block
drwxr-xr-x   3 root root          60 jun 29 13:02 bus
drwxr-xr-x   2 root root        3000 jun 29 13:02 char
crw-------   1 root root      5,   1 jun 29 13:17 console
crw------T   1 root root     10,  60 jun 29 13:02 cpu_dma_latency
drwxr-xr-x   5 root root         100 jun 29 13:02 disk
crw-rw---T+  1 root audio    14,   3 jun 29 13:02 dsp
crw-rw---T   1 root video    29,   0 jun 29 13:02 fb0
crw-rw---T   1 root video    29,   1 jun 29 13:02 fb1
lrwxrwxrwx   1 root root          13 jun 29 13:02 fd -> /proc/self/fd
crw-rw-rwT   1 root root      1,   7 jun 29 13:02 full
crw------T   1 root root     89,   1 jun 29 13:02 i2c-1
crw------T   1 root root     89,   2 jun 29 13:02 i2c-2
crw-rw---T   1 root dialout 204,  64 jun 29 13:02 imapx200_serial0
crw-rw---T   1 root dialout 204,  65 jun 29 13:02 imapx200_serial1
crw-rw---T   1 root dialout 204,  66 jun 29 13:02 imapx200_serial2
crw-rw---T   1 root dialout 204,  67 jun 29 13:02 imapx200_serial3
crw------T   1 root root    112, 112 jun 29 13:02 imapx200-vdec
crw------T   1 root root    113, 113 jun 29 13:02 imapx200-venc
drwxr-xr-x   3 root root         160 jun 29 13:02 input
crw------T   1 root root      1,  11 jun 29 13:02 kmsg
srw-rw-rw-   1 root root           0 jun 29 13:02 log
brw-rw---T   1 root disk     93,   0 jun 29 13:02 lol
brw-rw---T   1 root disk      7,   0 jun 29 13:02 loop0
brw-rw---T   1 root disk      7,   1 jun 29 13:02 loop1
brw-rw---T   1 root disk      7,   2 jun 29 13:02 loop2
brw-rw---T   1 root disk      7,   3 jun 29 13:02 loop3
brw-rw---T   1 root disk      7,   4 jun 29 13:02 loop4
brw-rw---T   1 root disk      7,   5 jun 29 13:02 loop5
brw-rw---T   1 root disk      7,   6 jun 29 13:02 loop6
brw-rw---T   1 root disk      7,   7 jun 29 13:02 loop7
lrwxrwxrwx   1 root root           9 jun 29 13:02 MAKEDEV -> /bin/true
crw-r----T   1 root kmem      1,   1 jun 29 13:02 mem
crw------T   1 root root     10,  61 jun 29 13:02 memalloc
crw-rw---T+  1 root audio    14,   0 jun 29 13:02 mixer
brw-rw---T   1 root floppy  179,   0 jun 29 13:02 mmcblk0
brw-rw---T   1 root floppy  179,   1 jun 29 13:02 mmcblk0p1
brw-rw---T   1 root floppy  179,   2 jun 29 13:02 mmcblk0p2
crw------T   1 root root     90,   0 jun 29 13:02 mtd0
crw------T   1 root root     90,   1 jun 29 13:02 mtd0ro
crw------T   1 root root     90,   2 jun 29 13:02 mtd1
crw------T   1 root root     90,   3 jun 29 13:02 mtd1ro
crw------T   1 root root     90,   4 jun 29 13:02 mtd2
crw------T   1 root root     90,   5 jun 29 13:02 mtd2ro
crw------T   1 root root     90,   6 jun 29 13:02 mtd3
crw------T   1 root root     90,   7 jun 29 13:02 mtd3ro
crw------T   1 root root     90,   8 jun 29 13:02 mtd4
crw------T   1 root root     90,   9 jun 29 13:02 mtd4ro
crw------T   1 root root     90,  10 jun 29 13:02 mtd5
crw------T   1 root root     90,  11 jun 29 13:02 mtd5ro
crw------T   1 root root     90,  12 jun 29 13:02 mtd6
crw------T   1 root root     90,  13 jun 29 13:02 mtd6ro
crw------T   1 root root     90,  14 jun 29 13:02 mtd7
crw------T   1 root root     90,  15 jun 29 13:02 mtd7ro
brw-rw---T   1 root disk     31,   0 jun 29 13:02 mtdblock0
brw-rw---T   1 root disk     31,   1 jun 29 13:02 mtdblock1
brw-rw---T   1 root disk     31,   2 jun 29 13:02 mtdblock2
brw-rw---T   1 root disk     31,   3 jun 29 13:02 mtdblock3
brw-rw---T   1 root disk     31,   4 jun 29 13:02 mtdblock4
brw-rw---T   1 root disk     31,   5 jun 29 13:02 mtdblock5
brw-rw---T   1 root disk     31,   6 jun 29 13:02 mtdblock6
brw-rw---T   1 root disk     31,   7 jun 29 13:02 mtdblock7
drwxr-xr-x   2 root root          60 jun 29 13:02 net
crw------T   1 root root     10,  59 jun 29 13:02 network_latency
crw------T   1 root root     10,  58 jun 29 13:02 network_throughput
crw-rw-rwT   1 root root      1,   3 jun 29 13:02 null
crw-------   1 root root    108,   0 jun 29 13:02 ppp
crw------T   1 root root     10,   1 jun 29 13:02 psaux
crw-rw-rwT   1 root root      5,   2 jun 29 13:20 ptmx
drwxr-xr-x   2 root root           0 ene  1  1970 pts
brw-rw---T   1 root disk      1,   0 jun 29 13:02 ram0
brw-rw---T   1 root disk      1,   1 jun 29 13:02 ram1
brw-rw---T   1 root disk      1,  10 jun 29 13:02 ram10
brw-rw---T   1 root disk      1,  11 jun 29 13:02 ram11
brw-rw---T   1 root disk      1,  12 jun 29 13:02 ram12
brw-rw---T   1 root disk      1,  13 jun 29 13:02 ram13
brw-rw---T   1 root disk      1,  14 jun 29 13:02 ram14
brw-rw---T   1 root disk      1,  15 jun 29 13:02 ram15
brw-rw---T   1 root disk      1,   2 jun 29 13:02 ram2
brw-rw---T   1 root disk      1,   3 jun 29 13:02 ram3
brw-rw---T   1 root disk      1,   4 jun 29 13:02 ram4
brw-rw---T   1 root disk      1,   5 jun 29 13:02 ram5
brw-rw---T   1 root disk      1,   6 jun 29 13:02 ram6
brw-rw---T   1 root disk      1,   7 jun 29 13:02 ram7
brw-rw---T   1 root disk      1,   8 jun 29 13:02 ram8
brw-rw---T   1 root disk      1,   9 jun 29 13:02 ram9
crw-rw-rwT   1 root root      1,   8 jun 29 13:02 random
crw-r--r-T   1 root root     10,  63 jun 29 13:02 rfkill
lrwxrwxrwx   1 root root           9 jun 29 13:02 root -> mmcblk0p2
crw------T   1 root root    254,   0 jun 29 13:02 rtc0
crw-rw---T+  1 root audio    14,   1 jun 29 13:02 sequencer
crw-rw---T+  1 root audio    14,   8 jun 29 13:02 sequencer2
lrwxrwxrwx   1 root root           8 jun 29 13:02 shm -> /run/shm
drwxr-xr-x   3 root root         160 jun 29 13:02 snd
lrwxrwxrwx   1 root root          15 jun 29 13:02 stderr -> /proc/self/fd/2
lrwxrwxrwx   1 root root          15 jun 29 13:02 stdin -> /proc/self/fd/0
lrwxrwxrwx   1 root root          15 jun 29 13:02 stdout -> /proc/self/fd/1
crw-rw-rwT   1 root root      5,   0 jun 29 13:02 tty
crw------T   1 root root      4,   0 jun 29 13:02 tty0
crw-rw----   1 root tty       4,   1 jun 29 13:02 tty1
crw------T   1 root root      4,  10 jun 29 13:02 tty10
crw------T   1 root root      4,  11 jun 29 13:02 tty11
crw------T   1 root root      4,  12 jun 29 13:02 tty12
crw------T   1 root root      4,  13 jun 29 13:02 tty13
crw------T   1 root root      4,  14 jun 29 13:02 tty14
crw------T   1 root root      4,  15 jun 29 13:02 tty15
crw------T   1 root root      4,  16 jun 29 13:02 tty16
crw------T   1 root root      4,  17 jun 29 13:02 tty17
crw------T   1 root root      4,  18 jun 29 13:02 tty18
crw------T   1 root root      4,  19 jun 29 13:02 tty19
crw-rw----   1 root tty       4,   2 jun 29 13:02 tty2
crw------T   1 root root      4,  20 jun 29 13:02 tty20
crw------T   1 root root      4,  21 jun 29 13:02 tty21
crw------T   1 root root      4,  22 jun 29 13:02 tty22
crw------T   1 root root      4,  23 jun 29 13:02 tty23
crw------T   1 root root      4,  24 jun 29 13:02 tty24
crw------T   1 root root      4,  25 jun 29 13:02 tty25
crw------T   1 root root      4,  26 jun 29 13:02 tty26
crw------T   1 root root      4,  27 jun 29 13:02 tty27
crw------T   1 root root      4,  28 jun 29 13:02 tty28
crw------T   1 root root      4,  29 jun 29 13:02 tty29
crw-rw----   1 root tty       4,   3 jun 29 13:02 tty3
crw------T   1 root root      4,  30 jun 29 13:02 tty30
crw------T   1 root root      4,  31 jun 29 13:02 tty31
crw------T   1 root root      4,  32 jun 29 13:02 tty32
crw------T   1 root root      4,  33 jun 29 13:02 tty33
crw------T   1 root root      4,  34 jun 29 13:02 tty34
crw------T   1 root root      4,  35 jun 29 13:02 tty35
crw------T   1 root root      4,  36 jun 29 13:02 tty36
crw------T   1 root root      4,  37 jun 29 13:02 tty37
crw------T   1 root root      4,  38 jun 29 13:02 tty38
crw------T   1 root root      4,  39 jun 29 13:02 tty39
crw-rw----   1 root tty       4,   4 jun 29 13:02 tty4
crw------T   1 root root      4,  40 jun 29 13:02 tty40
crw------T   1 root root      4,  41 jun 29 13:02 tty41
crw------T   1 root root      4,  42 jun 29 13:02 tty42
crw------T   1 root root      4,  43 jun 29 13:02 tty43
crw------T   1 root root      4,  44 jun 29 13:02 tty44
crw------T   1 root root      4,  45 jun 29 13:02 tty45
crw------T   1 root root      4,  46 jun 29 13:02 tty46
crw------T   1 root root      4,  47 jun 29 13:02 tty47
crw------T   1 root root      4,  48 jun 29 13:02 tty48
crw------T   1 root root      4,  49 jun 29 13:02 tty49
crw-rw----   1 root tty       4,   5 jun 29 13:02 tty5
crw------T   1 root root      4,  50 jun 29 13:02 tty50
crw------T   1 root root      4,  51 jun 29 13:02 tty51
crw------T   1 root root      4,  52 jun 29 13:02 tty52
crw------T   1 root root      4,  53 jun 29 13:02 tty53
crw------T   1 root root      4,  54 jun 29 13:02 tty54
crw------T   1 root root      4,  55 jun 29 13:02 tty55
crw------T   1 root root      4,  56 jun 29 13:02 tty56
crw------T   1 root root      4,  57 jun 29 13:02 tty57
crw------T   1 root root      4,  58 jun 29 13:02 tty58
crw------T   1 root root      4,  59 jun 29 13:02 tty59
crw-rw----   1 root tty       4,   6 jun 29 13:02 tty6
crw------T   1 root root      4,  60 jun 29 13:02 tty60
crw------T   1 root root      4,  61 jun 29 13:02 tty61
crw------T   1 root root      4,  62 jun 29 13:02 tty62
crw------T   1 root root      4,  63 jun 29 13:02 tty63
crw------T   1 root root      4,   7 jun 29 13:02 tty7
crw------T   1 root root      4,   8 jun 29 13:02 tty8
crw------T   1 root root      4,   9 jun 29 13:02 tty9
crw-rw---T   1 root dialout   4,  64 jun 29 13:02 ttyS0
crw-rw---T   1 root dialout   4,  65 jun 29 13:02 ttyS1
crw-rw---T   1 root dialout   4,  66 jun 29 13:02 ttyS2
crw-rw---T   1 root dialout   4,  67 jun 29 13:02 ttyS3
crw-rw-rwT   1 root root      1,   9 jun 29 13:02 urandom
crw------T   1 root root    189,   0 jun 29 13:02 usbdev1.1
crw------T   1 root root    189,   1 jun 29 13:02 usbdev1.2
crw------T   1 root root    189,   2 jun 29 13:02 usbdev1.3
crw------T   1 root root    189, 128 jun 29 13:02 usbdev2.1
crw------T   1 root root      7,   0 jun 29 13:02 vcs
crw------T   1 root root      7,   1 jun 29 13:02 vcs1
crw------T   1 root root      7,   2 jun 29 13:02 vcs2
crw------T   1 root root      7,   3 jun 29 13:02 vcs3
crw------T   1 root root      7,   4 jun 29 13:02 vcs4
crw------T   1 root root      7,   5 jun 29 13:02 vcs5
crw------T   1 root root      7,   6 jun 29 13:02 vcs6
crw------T   1 root root      7,   7 jun 29 13:02 vcs7
crw------T   1 root root      7, 128 jun 29 13:02 vcsa
crw------T   1 root root      7, 129 jun 29 13:02 vcsa1
crw------T   1 root root      7, 130 jun 29 13:02 vcsa2
crw------T   1 root root      7, 131 jun 29 13:02 vcsa3
crw------T   1 root root      7, 132 jun 29 13:02 vcsa4
crw------T   1 root root      7, 133 jun 29 13:02 vcsa5
crw------T   1 root root      7, 134 jun 29 13:02 vcsa6
crw------T   1 root root      7, 135 jun 29 13:02 vcsa7
prw-r-----   1 root adm            0 jun 29 13:19 xconsole
crw-rw-rwT   1 root root      1,   5 jun 29 13:02 zero
```

### CRUX

```
drwxr-xr-x 10 root  root        3580 Jun 29 13:25 .
drwxr-xr-x 20 root  root        4096 Jun 25 23:19 ..
crw-------  1 root  root     10,  62 Jun 29 13:25 ashmem
crw-rw---T  1 root  audio    14,   4 Jun 29 13:25 audio
drwxr-xr-x  2 root  root         760 Jun 29 13:25 block
drwxr-xr-x  3 root  root          60 Jun 29 13:25 bus
drwxr-xr-x  2 root  root        2760 Jun 29 13:25 char
crw-------  1 root  root      5,   1 Jun 29 13:25 console
lrwxrwxrwx  1 root  root          11 Jun 29 13:25 core -> /proc/kcore
crw-------  1 root  root     10,  60 Jun 29 13:25 cpu_dma_latency
drwxr-xr-x  5 root  root         100 Jun 29 13:25 disk
crw-rw---T  1 root  audio    14,   3 Jun 29 13:25 dsp
crw-rw----  1 root  video    29,   0 Jun 29 13:25 fb0
crw-rw----  1 root  video    29,   1 Jun 29 13:25 fb1
lrwxrwxrwx  1 root  root          13 Jun 29 13:25 fd -> /proc/self/fd
crw-rw-rw-  1 root  root      1,   7 Jun 29 13:25 full
crw-------  1 root  root     89,   1 Jun 29 13:25 i2c-1
crw-------  1 root  root     89,   2 Jun 29 13:25 i2c-2
crw-------  1 root  root    112, 112 Jun 29 13:25 imapx200-vdec
crw-------  1 root  root    113, 113 Jun 29 13:25 imapx200-venc
crw-------  1 root  root    204,  64 Jun 29 13:25 imapx200_serial0
crw-------  1 root  root    204,  65 Jun 29 13:25 imapx200_serial1
crw-------  1 root  root    204,  66 Jun 29 13:25 imapx200_serial2
crw-------  1 root  root    204,  67 Jun 29 13:25 imapx200_serial3
prw-------  1 root  root           0 Jun 29 13:25 initctl
drwxr-xr-x  3 root  root         160 Jun 29 13:25 input
crw-------  1 root  root      1,  11 Jun 29 13:25 kmsg
srw-rw-rw-  1 root  root           0 Jun 29 13:25 log
brw-rw----  1 root  disk     93,   0 Jun 29 13:25 lol
brw-rw----  1 root  disk      7,   0 Jun 29 13:25 loop0
brw-rw----  1 root  disk      7,   1 Jun 29 13:25 loop1
brw-rw----  1 root  disk      7,   2 Jun 29 13:25 loop2
brw-rw----  1 root  disk      7,   3 Jun 29 13:25 loop3
brw-rw----  1 root  disk      7,   4 Jun 29 13:25 loop4
brw-rw----  1 root  disk      7,   5 Jun 29 13:25 loop5
brw-rw----  1 root  disk      7,   6 Jun 29 13:25 loop6
brw-rw----  1 root  disk      7,   7 Jun 29 13:25 loop7
crw-r-----  1 root  kmem      1,   1 Jun 29 13:25 mem
crw-------  1 root  root     10,  61 Jun 29 13:25 memalloc
crw-rw---T  1 root  audio    14,   0 Jun 29 13:25 mixer
brw-rw----  1 root  disk    179,   0 Jun 29 13:25 mmcblk0
brw-rw----  1 root  disk    179,   1 Jun 29 13:25 mmcblk0p1
brw-rw----  1 root  disk    179,   2 Jun 29 13:25 mmcblk0p2
crw-------  1 root  root     90,   0 Jun 29 13:25 mtd0
crw-------  1 root  root     90,   1 Jun 29 13:25 mtd0ro
crw-------  1 root  root     90,   2 Jun 29 13:25 mtd1
crw-------  1 root  root     90,   3 Jun 29 13:25 mtd1ro
crw-------  1 root  root     90,   4 Jun 29 13:25 mtd2
crw-------  1 root  root     90,   5 Jun 29 13:25 mtd2ro
crw-------  1 root  root     90,   6 Jun 29 13:25 mtd3
crw-------  1 root  root     90,   7 Jun 29 13:25 mtd3ro
crw-------  1 root  root     90,   8 Jun 29 13:25 mtd4
crw-------  1 root  root     90,   9 Jun 29 13:25 mtd4ro
crw-------  1 root  root     90,  10 Jun 29 13:25 mtd5
crw-------  1 root  root     90,  11 Jun 29 13:25 mtd5ro
crw-------  1 root  root     90,  12 Jun 29 13:25 mtd6
crw-------  1 root  root     90,  13 Jun 29 13:25 mtd6ro
crw-------  1 root  root     90,  14 Jun 29 13:25 mtd7
crw-------  1 root  root     90,  15 Jun 29 13:25 mtd7ro
brw-rw----  1 root  disk     31,   0 Jun 29 13:25 mtdblock0
brw-rw----  1 root  disk     31,   1 Jun 29 13:25 mtdblock1
brw-rw----  1 root  disk     31,   2 Jun 29 13:25 mtdblock2
brw-rw----  1 root  disk     31,   3 Jun 29 13:25 mtdblock3
brw-rw----  1 root  disk     31,   4 Jun 29 13:25 mtdblock4
brw-rw----  1 root  disk     31,   5 Jun 29 13:25 mtdblock5
brw-rw----  1 root  disk     31,   6 Jun 29 13:25 mtdblock6
brw-rw----  1 root  disk     31,   7 Jun 29 13:25 mtdblock7
crw-------  1 root  root     10,  59 Jun 29 13:25 network_latency
crw-------  1 root  root     10,  58 Jun 29 13:25 network_throughput
crw-rw-rw-  1 root  root      1,   3 Jun 29 13:25 null
crw-------  1 root  root    108,   0 Jun 29 13:25 ppp
crw-------  1 root  root     10,   1 Jun 29 13:25 psaux
crw-rw-rw-  1 root  tty       5,   2 Jun 29 13:26 ptmx
drwxr-xr-x  2 root  root           0 Jan  1  1970 pts
brw-rw----  1 root  disk      1,   0 Jun 29 13:25 ram0
brw-rw----  1 root  disk      1,   1 Jun 29 13:25 ram1
brw-rw----  1 root  disk      1,  10 Jun 29 13:25 ram10
brw-rw----  1 root  disk      1,  11 Jun 29 13:25 ram11
brw-rw----  1 root  disk      1,  12 Jun 29 13:25 ram12
brw-rw----  1 root  disk      1,  13 Jun 29 13:25 ram13
brw-rw----  1 root  disk      1,  14 Jun 29 13:25 ram14
brw-rw----  1 root  disk      1,  15 Jun 29 13:25 ram15
brw-rw----  1 root  disk      1,   2 Jun 29 13:25 ram2
brw-rw----  1 root  disk      1,   3 Jun 29 13:25 ram3
brw-rw----  1 root  disk      1,   4 Jun 29 13:25 ram4
brw-rw----  1 root  disk      1,   5 Jun 29 13:25 ram5
brw-rw----  1 root  disk      1,   6 Jun 29 13:25 ram6
brw-rw----  1 root  disk      1,   7 Jun 29 13:25 ram7
brw-rw----  1 root  disk      1,   8 Jun 29 13:25 ram8
brw-rw----  1 root  disk      1,   9 Jun 29 13:25 ram9
crw-rw-rw-  1 root  root      1,   8 Jun 29 13:25 random
crw-r--r--  1 root  root     10,  63 Jun 29 13:25 rfkill
crw-------  1 root  root    254,   0 Jun 29 13:25 rtc0
crw-rw---T  1 root  audio    14,   1 Jun 29 13:25 sequencer
crw-rw---T  1 root  audio    14,   8 Jun 29 13:25 sequencer2
drwxrwxrwt  2 root  root          40 Jun 29 13:25 shm
drwxr-xr-x  3 root  root         160 Jun 29 13:25 snd
lrwxrwxrwx  1 root  root          15 Jun 29 13:25 stderr -> /proc/self/fd/2
lrwxrwxrwx  1 root  root          15 Jun 29 13:25 stdin -> /proc/self/fd/0
lrwxrwxrwx  1 root  root          15 Jun 29 13:25 stdout -> /proc/self/fd/1
crw-rw-rw-  1 root  tty       5,   0 Jun 29 13:25 tty
crw--w----  1 root  tty       4,   0 Jun 29 13:25 tty0
crw-------  1 sepen tty       4,   1 Jun 29 13:25 tty1
crw--w----  1 root  tty       4,  10 Jun 29 13:25 tty10
crw--w----  1 root  tty       4,  11 Jun 29 13:25 tty11
crw--w----  1 root  tty       4,  12 Jun 29 13:25 tty12
crw--w----  1 root  tty       4,  13 Jun 29 13:25 tty13
crw--w----  1 root  tty       4,  14 Jun 29 13:25 tty14
crw--w----  1 root  tty       4,  15 Jun 29 13:25 tty15
crw--w----  1 root  tty       4,  16 Jun 29 13:25 tty16
crw--w----  1 root  tty       4,  17 Jun 29 13:25 tty17
crw--w----  1 root  tty       4,  18 Jun 29 13:25 tty18
crw--w----  1 root  tty       4,  19 Jun 29 13:25 tty19
crw--w----  1 root  tty       4,   2 Jun 29 13:25 tty2
crw--w----  1 root  tty       4,  20 Jun 29 13:25 tty20
crw--w----  1 root  tty       4,  21 Jun 29 13:25 tty21
crw--w----  1 root  tty       4,  22 Jun 29 13:25 tty22
crw--w----  1 root  tty       4,  23 Jun 29 13:25 tty23
crw--w----  1 root  tty       4,  24 Jun 29 13:25 tty24
crw--w----  1 root  tty       4,  25 Jun 29 13:25 tty25
crw--w----  1 root  tty       4,  26 Jun 29 13:25 tty26
crw--w----  1 root  tty       4,  27 Jun 29 13:25 tty27
crw--w----  1 root  tty       4,  28 Jun 29 13:25 tty28
crw--w----  1 root  tty       4,  29 Jun 29 13:25 tty29
crw--w----  1 root  tty       4,   3 Jun 29 13:25 tty3
crw--w----  1 root  tty       4,  30 Jun 29 13:25 tty30
crw--w----  1 root  tty       4,  31 Jun 29 13:25 tty31
crw--w----  1 root  tty       4,  32 Jun 29 13:25 tty32
crw--w----  1 root  tty       4,  33 Jun 29 13:25 tty33
crw--w----  1 root  tty       4,  34 Jun 29 13:25 tty34
crw--w----  1 root  tty       4,  35 Jun 29 13:25 tty35
crw--w----  1 root  tty       4,  36 Jun 29 13:25 tty36
crw--w----  1 root  tty       4,  37 Jun 29 13:25 tty37
crw--w----  1 root  tty       4,  38 Jun 29 13:25 tty38
crw--w----  1 root  tty       4,  39 Jun 29 13:25 tty39
crw--w----  1 root  tty       4,   4 Jun 29 13:25 tty4
crw--w----  1 root  tty       4,  40 Jun 29 13:25 tty40
crw--w----  1 root  tty       4,  41 Jun 29 13:25 tty41
crw--w----  1 root  tty       4,  42 Jun 29 13:25 tty42
crw--w----  1 root  tty       4,  43 Jun 29 13:25 tty43
crw--w----  1 root  tty       4,  44 Jun 29 13:25 tty44
crw--w----  1 root  tty       4,  45 Jun 29 13:25 tty45
crw--w----  1 root  tty       4,  46 Jun 29 13:25 tty46
crw--w----  1 root  tty       4,  47 Jun 29 13:25 tty47
crw--w----  1 root  tty       4,  48 Jun 29 13:25 tty48
crw--w----  1 root  tty       4,  49 Jun 29 13:25 tty49
crw--w----  1 root  tty       4,   5 Jun 29 13:25 tty5
crw--w----  1 root  tty       4,  50 Jun 29 13:25 tty50
crw--w----  1 root  tty       4,  51 Jun 29 13:25 tty51
crw--w----  1 root  tty       4,  52 Jun 29 13:25 tty52
crw--w----  1 root  tty       4,  53 Jun 29 13:25 tty53
crw--w----  1 root  tty       4,  54 Jun 29 13:25 tty54
crw--w----  1 root  tty       4,  55 Jun 29 13:25 tty55
crw--w----  1 root  tty       4,  56 Jun 29 13:25 tty56
crw--w----  1 root  tty       4,  57 Jun 29 13:25 tty57
crw--w----  1 root  tty       4,  58 Jun 29 13:25 tty58
crw--w----  1 root  tty       4,  59 Jun 29 13:25 tty59
crw--w----  1 root  tty       4,   6 Jun 29 13:25 tty6
crw--w----  1 root  tty       4,  60 Jun 29 13:25 tty60
crw--w----  1 root  tty       4,  61 Jun 29 13:25 tty61
crw--w----  1 root  tty       4,  62 Jun 29 13:25 tty62
crw--w----  1 root  tty       4,  63 Jun 29 13:25 tty63
crw--w----  1 root  tty       4,   7 Jun 29 13:25 tty7
crw--w----  1 root  tty       4,   8 Jun 29 13:25 tty8
crw--w----  1 root  tty       4,   9 Jun 29 13:25 tty9
crw-rw----  1 root  dialout   4,  64 Jun 29 13:25 ttyS0
crw-rw----  1 root  dialout   4,  65 Jun 29 13:25 ttyS1
crw-rw----  1 root  dialout   4,  66 Jun 29 13:25 ttyS2
crw-rw----  1 root  dialout   4,  67 Jun 29 13:25 ttyS3
crw-rw-rw-  1 root  root      1,   9 Jun 29 13:25 urandom
crw-------  1 root  root    189,   0 Jun 29 13:25 usbdev1.1
crw-------  1 root  root    189,   1 Jun 29 13:25 usbdev1.2
crw-------  1 root  root    189,   2 Jun 29 13:25 usbdev1.3
crw-------  1 root  root    189, 128 Jun 29 13:25 usbdev2.1
crw-rw----  1 root  tty       7,   0 Jun 29 13:25 vcs
crw-rw----  1 root  tty       7,   1 Jun 29 13:25 vcs1
crw-rw----  1 root  tty       7, 128 Jun 29 13:25 vcsa
crw-rw----  1 root  tty       7, 129 Jun 29 13:25 vcsa1
crw-rw-rw-  1 root  root      1,   5 Jun 29 13:25 zero
```


## Wi-Fi interface ra0: Kirbian vs CRUX

### Kirbian: /sys/class/net/ra0

```
drwxr-xr-x 5 root root    0 jun 29 13:02 .
drwxr-xr-x 3 root root    0 jun 29 13:02 ..
-r--r--r-- 1 root root 4096 jun 29 13:22 address
-r--r--r-- 1 root root 4096 jun 29 13:22 addr_len
-r--r--r-- 1 root root 4096 jun 29 13:22 broadcast
-r--r--r-- 1 root root 4096 jun 29 13:22 carrier
lrwxrwxrwx 1 root root    0 jun 29 13:02 device -> ../../../1-3
-r--r--r-- 1 root root 4096 jun 29 13:22 dev_id
-r--r--r-- 1 root root 4096 jun 29 13:22 dormant
-r--r--r-- 1 root root 4096 jun 29 13:22 features
-rw-r--r-- 1 root root 4096 jun 29 13:19 flags
-rw-r--r-- 1 root root 4096 jun 29 13:22 ifalias
-r--r--r-- 1 root root 4096 jun 29 13:22 ifindex
-r--r--r-- 1 root root 4096 jun 29 13:22 iflink
-r--r--r-- 1 root root 4096 jun 29 13:22 link_mode
-rw-r--r-- 1 root root 4096 jun 29 13:22 mtu
-r--r--r-- 1 root root 4096 jun 29 13:22 operstate
drwxr-xr-x 2 root root    0 jun 29 13:22 power
drwxr-xr-x 2 root root    0 jun 29 13:19 statistics
lrwxrwxrwx 1 root root    0 jun 29 13:22 subsystem -> ../../../../../../../class/net
-rw-r--r-- 1 root root 4096 jun 29 13:22 tx_queue_len
-r--r--r-- 1 root root 4096 jun 29 13:02 type
-rw-r--r-- 1 root root 4096 jun 29 13:22 uevent
drwxr-xr-x 2 root root    0 jun 29 13:22 wireless
```

### CRUX: /sys/class/net/ra0

```
drwxr-xr-x 5 root root    0 Jun 29 13:25 .
drwxr-xr-x 3 root root    0 Jun 29 13:25 ..
-r--r--r-- 1 root root 4096 Jun 29 13:26 addr_len
-r--r--r-- 1 root root 4096 Jun 29 13:26 address
-r--r--r-- 1 root root 4096 Jun 29 13:26 broadcast
-r--r--r-- 1 root root 4096 Jun 29 13:26 carrier
-r--r--r-- 1 root root 4096 Jun 29 13:26 dev_id
lrwxrwxrwx 1 root root    0 Jun 29 13:26 device -> ../../../1-3
-r--r--r-- 1 root root 4096 Jun 29 13:26 dormant
-r--r--r-- 1 root root 4096 Jun 29 13:26 features
-rw-r--r-- 1 root root 4096 Jun 29 13:26 flags
-rw-r--r-- 1 root root 4096 Jun 29 13:26 ifalias
-r--r--r-- 1 root root 4096 Jun 29 13:26 ifindex
-r--r--r-- 1 root root 4096 Jun 29 13:26 iflink
-r--r--r-- 1 root root 4096 Jun 29 13:26 link_mode
-rw-r--r-- 1 root root 4096 Jun 29 13:26 mtu
-r--r--r-- 1 root root 4096 Jun 29 13:26 operstate
drwxr-xr-x 2 root root    0 Jun 29 13:26 power
drwxr-xr-x 2 root root    0 Jun 29 13:26 statistics
lrwxrwxrwx 1 root root    0 Jun 29 13:25 subsystem -> ../../../../../../../class/net
-rw-r--r-- 1 root root 4096 Jun 29 13:26 tx_queue_len
-r--r--r-- 1 root root 4096 Jun 29 13:26 type
-rw-r--r-- 1 root root 4096 Jun 29 13:25 uevent
drwxr-xr-x 2 root root    0 Jun 29 13:26 wireless
```
