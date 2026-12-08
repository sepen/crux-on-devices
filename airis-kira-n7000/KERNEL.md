# Kernel

The only kernel that boots this device is the vendor **2.6.32.9** shipped with
Kirbian ([boot/config-2.6.32.9](boot/config-2.6.32.9)). It has no devtmpfs, so
the CRUX rootfs runs udev 175 instead of eudev (see [ROOTFS.md](ROOTFS.md)).

These notes record the attempts to build a kernel natively with a modern
toolchain (in a CRUX-ARM chroot on the [odroid-xu4](../odroid-xu4)), so the
next try does not start from zero.

- [Fixes for old kernels and modern toolchains](#fixes-for-old-kernels-and-modern-toolchains)
- [Attempt 1: Kirbian 2.6.32.9](#attempt-1-kirbian-26329)
- [Attempt 2: Sylvania stock kernel with gcc 5](#attempt-2-sylvania-stock-kernel-with-gcc-5)
- [Attempt 3: Sylvania stock kernel with gcc 4.8](#attempt-3-sylvania-stock-kernel-with-gcc-48)
- [Attempt 4: imapx210-nb-linux-kernel 2.6.35](#attempt-4-imapx210-nb-linux-kernel-2635)


## Fixes for old kernels and modern toolchains

The same problems show up in every tree below.

**Makefile.** Take `ARCH` and `CROSS_COMPILE` from the environment instead of
the hardcoded values, and clear the vendor `EXTRAVERSION`:

```sh
sed -i 's/EXTRAVERSION =.*/EXTRAVERSION =/' Makefile
```

**`uninitialized_var()`** no longer compiles (`'tty' undeclared`,
`'writeback_index' undeclared`, ...). Drop the macro everywhere:

```sh
grep -rl "uninitialized_var(" --include='*.c' --include='*.h' . | while read f; do
    sed -i -E 's/uninitialized_var\(([a-zA-Z_][a-zA-Z0-9_]*)\)/\1/g' "$f"
done
```

**Perl.** Modern Perl rejects `defined(@array)`
(`Can't use 'defined(@array)' ... at kernel/timeconst.pl`):

```sh
find . -type f -name '*.pl' -exec sed -i -E 's/defined\(([@%][a-zA-Z0-9_]+)\)/\1/g' {} +
```

**`return_address` defined twice** (`armksyms.o` and `return_address.o`) with
gcc 5: disable `CONFIG_FTRACE` and `CONFIG_ARM_UNWIND`.

**`tty_port_users` defined twice** (`init/main.o` and `init/mounts.o`):

```sh
sed -i 's/^extern inline int tty_port_users/static inline int tty_port_users/' include/linux/tty.h
```

**uImage.** Install `u-boot-tools` so `scripts/mkuboot.sh` finds the host
`mkimage` rather than `scripts/mkimage`, and drop the vendor's copy to
`/tftpboot` from `arch/arm/boot/Makefile`:

```diff
@@ -81,9 +81,6 @@ $(obj)/uImage:        $(obj)/zImage FORCE
        $(call if_changed,uimage)
        @echo '  Image $@ is ready'

-#      cp -f arch/arm/boot/uImage /home/zhjun/ubuntu_rootfs
-       cp -f arch/arm/boot/uImage /tftpboot
-
 $(obj)/bootp/bootp: $(obj)/zImage initrd FORCE
```


## Attempt 1: Kirbian 2.6.32.9

Tree: [sepen/linux-2.6.32-imapx200](https://github.com/sepen/linux-2.6.32-imapx200).

The config comes from Kirbian's `kernel-2.6.32-swap.tar.gz` on SourceForge,
inside `linux-2.6.32.9.tar.gz` as `boot/config-2.6.32.9`:

```
$ tar tvf kernel-2.6.32-swap.tar.gz
./linux-2.6.32.9.tar.gz
./uImage
./wifi/rt5370sta.ko
./wifi/config.mk
```

Added on top: `/proc/config.gz`, ext4 and devtmpfs, which the CRUX-ARM rootfs
needs to run a current udev.

**Result:** it boots, but the screen fades to white. `make menuconfig` drops
the vendor LCD options, so append them to `.config` again afterwards:

```sh
cat >> .config <<'EOF'
CONFIG_IG_LCD_POWERS=y
CONFIG_IG_LCD_33="GPO10"
CONFIG_IG_LCD_AVDD="GPO11"
CONFIG_IG_LCD_VGH="N"
CONFIG_IG_LCD_VGL="N"
CONFIG_IG_LCD_BACKLIGHT="GPF6"
CONFIG_LCD_FLD0800R06A=y
CONFIG_IG_LCDRES_800x480=y
EOF
```


## Attempt 2: Sylvania stock kernel with gcc 5

Source: `android-linux-2.6.32.9-union-release`, the Sylvania tablet stock
kernel that Kirbian keeps on SourceForge, referenced in
[this thread](https://web.archive.org/web/20111122075349/http://www.androidtablets.net/forum/sylvania-tablets/18733-source-code.html).

- `include/linux/compiler-gcc5.h` is missing. Copying it from another kernel
  breaks the build; an empty file (`touch`) works better.
- Apply the [common fixes](#fixes-for-old-kernels-and-modern-toolchains).
- `drivers/memalloc/*.bin` are prebuilt objects with `.ARM.exidx` and
  `.ARM.extab` sections. Strip them:

```sh
for f in drivers/memalloc/*.bin; do
objcopy \
  --remove-section=.ARM.exidx.init.text \
  --remove-section=.ARM.extab.init.text \
  --remove-section=.rel.ARM.exidx.init.text \
  --remove-section=.ARM.exidx.exit.text \
  --remove-section=.ARM.extab.exit.text \
  --remove-section=.rel.ARM.exidx.exit.text \
  "$f" \
  "$f".tmp && mv "$f".tmp "$f"
done
```

**Result:** no working build recorded with gcc 5; attempt 3 switched to gcc 4.8.


## Attempt 3: Sylvania stock kernel with gcc 4.8

Same tree, built with the `gcc48*` ports (taken from the 3.8 efikamx-arm
overlay, now in [imapx200-arm](https://github.com/sepen/crux-ports-imapx200-arm)),
installed under `/usr/gcc48`.

- Makefile: `CROSS_COMPILE` from the environment, and `ld` and `ar` hardcoded
  to `/usr/gcc48/bin/ld` and `/usr/gcc48/bin/ar`.
- `scripts/mkuboot.sh` patched to use the host `mkimage`.

```sh
export LD_LIBRARY_PATH=/usr/gcc48/lib:$LD_LIBRARY_PATH
make ARCH=arm CROSS_COMPILE=/usr/gcc48/bin/arm-unknown-linux-gnueabihf- mrproper
cp $SRC/config-$version .config
make ARCH=arm CROSS_COMPILE=/usr/gcc48/bin/arm-unknown-linux-gnueabihf-
```

**Result:** the uImage builds, but boot stops at `Booting from SD card...`.
Adding devtmpfs and ext4 with `menuconfig` did not change it.


## Attempt 4: imapx210-nb-linux-kernel 2.6.35

Tree: [wrieden/imapx210-nb-linux-kernel](https://github.com/wrieden/imapx210-nb-linux-kernel),
a 2.6.35 for IMAPX200 netbooks.

Changes, to push to a fork:

- Makefile: no hardcoded `CROSS_COMPILE` and `ARCH`.
- Config: drop `LOCALVERSION="-infoTM"`; add `/proc/config.gz` and ext4;
  drop ext3 extended attributes; disable `FTRACE`, `ARM_UNWIND` and
  `MAGIC_SYSRQ`.
- The [common fixes](#fixes-for-old-kernels-and-modern-toolchains)
  (`uninitialized_var`, Perl, `mkuboot.sh`). The `uninitialized_var` cleanup
  should be its own commit in the tree.

**Result:** it builds (`Linux-2.6.35.7+`, load address `0x40008000`), but the
config forces a command line that does not match this device:

```
CONFIG_CMDLINE="mem=256M root=/dev/mmcblk0p2 console=ttySAC3,115200 console=tty0"
CONFIG_CMDLINE_FORCE=y
```

The Kirbian kernel does not force it (and u-boot passes
`mem=256M root=/dev/mmcblk0p2`):

```
CONFIG_CMDLINE="noinitrd root=/dev/nfs nfsroot=192.168.0.155:/home/zhjun/busybox,proto=tcp,nolock ip=192.168.0.20:192.168.0.155:192.168.0.1:255.255.255.0::eth0:off console=ttySAC2,115200"
```

Relevant differences between both configs (`-` 2.6.32.9, `+` 2.6.35.7): the
2.6.35 tree targets a different board, with another LCD panel and codec power
pin, and Ralink rt2x00 Wi-Fi instead of the vendor driver.

```diff
+CONFIG_BROKEN=y
-CONFIG_SYSVIPC=y
-CONFIG_SYSVIPC_SYSCTL=y
-CONFIG_POSIX_MQUEUE=y
-CONFIG_POSIX_MQUEUE_SYSCTL=y
-CONFIG_SLOW_WORK=y
-CONFIG_IOSCHED_AS=y
-CONFIG_PANIC_DUMP=y
-CONFIG_FBCON_DRAW_PANIC_TEXT=y
-CONFIG_PM_SHUT_DOWN=y
-CONFIG_PM_SHUT_DOWN_SEC=1800
-CONFIG_KSM=y
+CONFIG_RT2800USB=y
+CONFIG_RT2800USB_RT30XX=y
+CONFIG_RT2800USB_RT35XX=y
+CONFIG_RT2X00_LIB_USB=y
+CONFIG_RT2X00_LIB_FIRMWARE=y
-CONFIG_LCD_FLD0800R06A=y
+CONFIG_LCD_HSD070IDW1=y
-CONFIG_CODEC_ES8328_POWER="GPO02"
+CONFIG_CODEC_ES8328_POWER="GPP7"
-CONFIG_CODEC_ES8328_ALT=y
-CONFIG_CODEC_ES8328_ALT_SRC="es8328/nbpc724.c"
```
