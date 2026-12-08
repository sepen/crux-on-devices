No se como llegué a este kernel para IMAPX200
https://github.com/wrieden/imapx210-nb-linux-kernel.git

El caso es que es kernel 2.6.35 en lugar del 2.6.32 de kirbian (sylvania)

Lo tengo en el chroot del odroid en este directorio dentro del chroot:
/home/sepen/devel/crux-ports-arm-imapx200/linux-imapx200/imapx210-nb-linux-kernel


IMPORTANTE:
- borre el directorio (git clone) por falta de espacio en disco
- guarde el diff como:
  - ~/devel/crux-ports-imapx200-arm/linux-imapx200/imapx210-nb-linux-kernel.2.6.35.diff
- el config como:
  - ~/devel/crux-ports-imapx200-arm/linux-imapx200/imapx210-nb-linux-kernel.2.6.35.config


Cosas que he cambiado y debere pushear a mi fork:

- Le quito el hardcode CROSS_COMPILE y ARCH en el Makefile

- Le quito el LOCALVERSION="-infoTM" del config

- Le doy /proc/config.gz support

- Le doy soporte ext4 y quito de ext3 extended attributes

- Tengo que quitar FTRACE, UNWIND del kernel o peta con gcc5 directamente y le quito tambien MAGIC_SYSRQ
```
arch/arm/kernel/.return_address.o.cmd:1:cmd_arch/arm/kernel/return_address.o := gcc -Wp,-MD,arch/arm/kernel/.return_address.o.d -nostdinc -isystem /usr/lib/gcc/arm-unknown-linux-gnueabihf/5.4.0/include -I/home/sepen/devel/crux-ports-arm-imapx200/linux-imapx200/imapx210-nb-linux-kernel/arch/arm/include -Iinclude -include include/generated/autoconf.h -D__KERNEL__ -mlittle-endian -Iarch/arm/mach-imapx200/include -Iarch/arm/plat-imap/include -Wall -Wundef -Wstrict-prototypes -Wno-trigraphs -fno-strict-aliasing -fno-common -Werror-implicit-function-declaration -Wno-format-security -fno-delete-null-pointer-checks -Os -marm -mabi=aapcs-linux -mno-thumb-interwork -funwind-tables -D__LINUX_ARM_ARCH__=6 -march=armv6k -mtune=arm1136j-s -msoft-float -Uarm -Wframe-larger-than=1024 -fno-stack-protector -fomit-frame-pointer -Wdeclaration-after-statement -Wno-pointer-sign -fno-strict-overflow -fconserve-stack -D"KBUILD_STR(s)=\#s" -D"KBUILD_BASENAME=KBUILD_STR(return_address)" -D"KBUILD_MODNAME=KBUILD_STR(return_address)" -c -o arch/arm/kernel/return_address.o arch/arm/kernel/return_address.c
```

- Tengo que parchear exit.c
```
kernel/exit.c: In function '__exit_signal': kernel/exit.c:84:9: warning: parameter names (without types) in function declaration struct tty_struct *uninitialized_var(tty); ^ kernel/exit.c:94:3: error: 'tty' undeclared (first use in this function) tty = sig->tty; ^ kernel/exit.c:94:3: note: each undeclared identifier is reported only once for each function it appears in CC arch/arm/kernel/init_task.o make[1]: *** [scripts/Makefile.build:230: kernel/exit.o] Error 1 make: *** [Makefile:885: kernel] Error 2 make: *** Waiting for unfinished jobs.... AS arch/arm/mm/abort-ev6.o
```
```
sed -i 's/struct tty_struct \*uninitialized_var(tty);/struct tty_struct *tty;/' kernel/exit.c
```

- Error con perl moderno
```
Can't use 'defined(@array)' (Maybe you should just omit the defined()?) at kernel/timeconst.pl line 373.
make[1]: *** [/home/sepen/devel/crux-ports-arm-imapx200/linux-imapx200/imapx210-nb-linux-kernel/kernel/Makefile:138: kernel/timeconst.h] Error 255
make: *** [Makefile:885: kernel] Error 2
```
Fix para Perl moderno
```
sed -i 's/defined(@val)/@val/g' kernel/timeconst.pl
```

- Tengo que parchear page-writeback.c
```
In file included from mm/page-writeback.c:21:0:
include/linux/pagemap.h: In function 'fault_in_pages_readable':
include/linux/pagemap.h:415:16: warning: variable 'c' set but not used [-Wunused-but-set-variable]
  volatile char c;
                ^
mm/page-writeback.c: In function 'write_cache_pages':
mm/page-writeback.c:830:2: warning: parameter names (without types) in function declaration
  pgoff_t uninitialized_var(writeback_index);
  ^
mm/page-writeback.c:839:3: error: 'writeback_index' undeclared (first use in this function)
   writeback_index = mapping->writeback_index; /* prev offset */
   ^
mm/page-writeback.c:839:3: note: each undeclared identifier is reported only once for each function it appears in
make[1]: *** [scripts/Makefile.build:231: mm/page-writeback.o] Error 1
make: *** [Makefile:885: mm] Error 2
```
```
sed -i 's/pgoff_t uninitialized_var(writeback_index);/pgoff_t writeback_index;/' mm/page-writeback.c
```
...
esto se va a repetir mucho, ya que uninitialized_var aparece muchas veces asi que lo mejor es quitarlos todos

```
grep -rl "uninitialized_var(" --include='*.c' --include='*.h' . | while read f; do
    sed -i -E 's/uninitialized_var\(([a-zA-Z_][a-zA-Z0-9_]*)\)/\1/g' "$f"
done
```
^^ esto arregla bastante, asi que lo ideal seria dejar esto como un commit en el sourcecode git


- ojo hay que instalar u-boot-tools para tener mkimage y que no pille el de scripts/mkimage, leer scripts/mkuboot.sh que he tenido que parchearlo

Y finalmente compila
```
$ make
  CHK     include/linux/version.h
  CHK     include/generated/utsrelease.h
make[1]: 'include/generated/mach-types.h' is up to date.
  CALL    scripts/checksyscalls.sh
  CHK     include/generated/compile.h
  Kernel: arch/arm/boot/Image is ready
  SHIPPED arch/arm/boot/compressed/lib1funcs.S
  AS      arch/arm/boot/compressed/lib1funcs.o
  LD      arch/arm/boot/compressed/vmlinux
  Building modules, stage 2.
  MODPOST 1 modules
  OBJCOPY arch/arm/boot/zImage
  Kernel: arch/arm/boot/zImage is ready
  UIMAGE  arch/arm/boot/uImage
Image Name:   Linux-2.6.35.7+
Created:      Tue Jun 23 12:56:40 2026
Image Type:   ARM Linux Kernel Image (uncompressed)
Data Size:    2534752 Bytes = 2475.34 kB = 2.42 MB
Load Address: 40008000
Entry Point:  40008000
  Image arch/arm/boot/uImage is ready
```

El problema es que la uImage resultante trae un  CONFIG_CMDLINE forzado
```
CONFIG_CMDLINE="mem=256M root=/dev/mmcblk0p2 console=ttySAC3,115200 console=tty0"
CONFIG_CMDLINE_FORCE=y
```
Mientras que el que funciona de kirbian no esta forzado y difiere
```
CONFIG_CMDLINE="noinitrd root=/dev/nfs nfsroot=192.168.0.155:/home/zhjun/busybox,proto=tcp,nolock ip=192.168.0.20:192.168.0.155:192.168.0.1:255.255.255.0::eth0:off console=ttySAC2,115200"
```

Cosas que difieren en ambos que considero relevante
```
--- config-2.6.32.9
+++ config-2.6.35.7

+CONFIG_GENERIC_TIME=y
+CONFIG_ARCH_USES_GETTIMEOFFSET=y
+CONFIG_HAVE_PROC_CPU=y

+CONFIG_NEED_DMA_MAP_STATE=y

+CONFIG_BROKEN=y

+CONFIG_HAVE_KERNEL_GZIP=y
+CONFIG_HAVE_KERNEL_LZMA=y
+CONFIG_HAVE_KERNEL_LZO=y
+CONFIG_KERNEL_GZIP=y
 CONFIG_SWAP=y
-CONFIG_SYSVIPC=y
-CONFIG_SYSVIPC_SYSCTL=y
-CONFIG_POSIX_MQUEUE=y
-CONFIG_POSIX_MQUEUE_SYSCTL=y

-CONFIG_SLOW_WORK=y

-CONFIG_IOSCHED_AS=y

+CONFIG_INLINE_SPIN_UNLOCK=y
+CONFIG_INLINE_SPIN_UNLOCK_IRQ=y
+CONFIG_INLINE_READ_UNLOCK=y
+CONFIG_INLINE_READ_UNLOCK_IRQ=y
+CONFIG_INLINE_WRITE_UNLOCK=y
+CONFIG_INLINE_WRITE_UNLOCK_IRQ=y

-CONFIG_PANIC_DUMP=y
-CONFIG_FBCON_DRAW_PANIC_TEXT=y

-CONFIG_PM_SHUT_DOWN=y
-CONFIG_PM_SHUT_DOWN_SEC=1800

-CONFIG_CPU_32=y
+CONFIG_ARM_DMA_MEM_BUFFERABLE=y
+CONFIG_CPU_HAS_PMU=y

-CONFIG_HAVE_MLOCK=y
-CONFIG_HAVE_MLOCKED_PAGE_BIT=y
-CONFIG_KSM=y

-CONFIG_EEPROM_93CX6=m

-CONFIG_WLAN_80211=y
-CONFIG_USB_NET_RNDIS_WLAN=m
-CONFIG_RTL8187=m
-CONFIG_ATH_COMMON=m
-CONFIG_AR9170_USB=m
+CONFIG_RT2500USB=y
+CONFIG_RT73USB=y
+CONFIG_RT2800USB=y
+CONFIG_RT2800USB_RT30XX=y
+CONFIG_RT2800USB_RT35XX=y
+CONFIG_RT2800USB_UNKNOWN=y
+CONFIG_RT2800_LIB=y
+CONFIG_RT2X00_LIB_USB=y
+CONFIG_RT2X00_LIB=y
+CONFIG_RT2X00_LIB_HT=y
+CONFIG_RT2X00_LIB_FIRMWARE=y
+CONFIG_RT2X00_LIB_CRYPTO=y
+CONFIG_RT2X00_LIB_LEDS=y

+CONFIG_LCD_HSD070IDW1=y
-CONFIG_LCD_FLD0800R06A=y

-CONFIG_CODEC_ES8328_POWER="GPO02"
+CONFIG_CODEC_ES8328_POWER="GPP7"
-CONFIG_CODEC_ES8328_ALT=y
-CONFIG_CODEC_ES8328_ALT_SRC="es8328/nbpc724.c"
```
