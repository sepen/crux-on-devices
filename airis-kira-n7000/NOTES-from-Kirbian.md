
dmesg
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

cpuinfo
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

lsusb
```
airis@kirbian ~ $ lsusb
Bus 001 Device 001: ID 1d6b:0002 Linux Foundation 2.0 root hub
Bus 002 Device 001: ID 1d6b:0001 Linux Foundation 1.1 root hub
Bus 001 Device 002: ID 05e3:0608 Genesys Logic, Inc. USB-2.0 4-Port HUB
Bus 001 Device 003: ID 148f:2070 Ralink Technology, Corp. RT2070 Wireless Adapter
```

lshw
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

cmdline
```
airis@kirbian ~ $ cat /proc/cmdline
mem=256M root=/dev/mmcblk0p2
```

partitions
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

filesystems
```

```
