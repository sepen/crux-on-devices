

Me baso en el overlay 3.8 de crux-ports-efikamx-arm que usa gcc48 y todas sus deps

Edito el Makefile:
- CROSS_COMPILE cogido del environment en lugar de hardcode
- ld y ar sin prefijo CROSS_COMPILE y hardcode a /usr/gcc48/bin/ld /usr/gcc48/bin/ar
- sed 's/EXTRAVERSION =.*/EXTRAVERSION =/' -i Makefile

Parche para Perl
- find . -type f -name '*.pl' -exec sed -i -E 's/defined\(([@%][a-zA-Z0-9_]+)\)/\1/g' {

Hacer zImage
- export LD_LIBRARY_PATH=/usr/gcc48/lib:$LD_LIBRARY_PATH
- make V=1 ARCH=arm CROSS_COMPILE=/usr/gcc48/bin/arm-unknown-linux-gnueabihf- mrproper
- cp $SRC/config-$version .config
- make V=1 ARCH=arm CROSS_COMPILE=/usr/gcc48/bin/arm-unknown-linux-gnueabihf-


He modificado tambien scripts/mkuboot.sh para que lo coja del host

A parte hace algo raro con tftpboot:
```
cp -f arch/arm/boot/uImage /tftpboot
cp: cannot create regular file '/tftpboot': Permission denied
make[1]: *** [/home/sepen/devel/crux-ports-arm-imapx200/linux-imapx200/gcc48-sylvania-stock-kernel/android-linux-2.6.32.9-union-release/arch/arm/boot/Makefile:84: arch/arm/boot/uImage] Error 1
make: *** [/home/sepen/devel/crux-ports-arm-imapx200/linux-imapx200/gcc48-sylvania-stock-kernel/android-linux-2.6.32.9-union-release/arch/arm/Makefile:257: uImage] Error 2
```

```
) grep tftpboot -r  arch/arm/
arch/arm/boot/Makefile: cp -f arch/arm/boot/uImage /tftpboot
```

```
) diff -purN arch/arm/boot/Makefile~ arch/arm/boot/Makefile
--- arch/arm/boot/Makefile~     2011-05-20 02:50:23.000000000 +0000
+++ arch/arm/boot/Makefile      2026-06-24 18:48:01.695787800 +0000
@@ -81,9 +81,6 @@ $(obj)/uImage:        $(obj)/zImage FORCE
        $(call if_changed,uimage)
        @echo '  Image $@ is ready'

-#      cp -f arch/arm/boot/uImage /home/zhjun/ubuntu_rootfs
-       cp -f arch/arm/boot/uImage /tftpboot
-
 $(obj)/bootp/bootp: $(obj)/zImage initrd FORCE
        $(Q)$(MAKE) $(build)=$(obj)/bootp $@
        @:
```


Al final compila y genera uImage pero no arranca

```
) make ARCH=arm CROSS_COMPILE=/usr/gcc48/bin/arm-unknown-linux-gnueabihf-
```

Booting from SD card...

Ahi se queda asi que he tirado de menuconfig y he añadido devtmpfs, ext4 y alguna cosa mas
```
) make ARCH=arm CROSS_COMPILE=/usr/gcc48/bin/arm-unknown-linux-gnueabihf- menuconfig
```

Pero tampoco ..
