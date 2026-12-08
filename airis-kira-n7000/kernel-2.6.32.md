https://github.com/sepen/linux-2.6.32-imapx200

- He pillado el config-2.6.32.9 que viene en los files de Kirbian en sourceforge
  dentro de kernel-2.6.32-swap.tar.gz
```
❯ tar tvf kernel-2.6.32-swap.tar.gz
drwxr-xr-x root/root         0 2013-02-12 02:26 ./
-rw-r--r-- root/root   4389449 2013-02-12 02:10 ./linux-2.6.32.9.tar.gz
-rw-r--r-- root/root   2491488 2013-02-12 02:09 ./uImage
drwxr-xr-x root/root         0 2013-02-12 02:24 ./wifi/
-rw-r--r-- root/root    852299 2013-02-12 02:19 ./wifi/rt5370sta.ko
-rw-r--r-- root/root     28248 2012-12-16 02:40 ./wifi/config.mk
```
```
❯ tar tvf linux-2.6.32.9.tar.gz|grep config
-rw-r--r-- root/root     55492 2013-02-12 02:10 ./boot/config-2.6.32.9
```
- Le he metido el proc/config.gz, el soporte para ext4 y devtmpfs
  Esto es lo que necesito aparte de lo que kirbian lleva para poder usar crux-arm rootfs (que requiere udev sin MAKEDEVS)

He conseguido arrancar pero se funde a blanco y he visto que el make menuconfig quita CONFIG original, esto debería ser append
```
❯ grep -i IG_LCD config-2.6.32.9|grep -v ^#
CONFIG_LCD_FOR_PRODUCT=y
CONFIG_LCD_ENABLE_IRQ=y
CONFIG_LCD_CLASS_DEVICE=y
CONFIG_IG_LCD_POWERS=y
CONFIG_IG_LCD_33="GPO10"
CONFIG_IG_LCD_AVDD="GPO11"
CONFIG_IG_LCD_VGH="N"
CONFIG_IG_LCD_VGL="N"
CONFIG_IG_LCD_BACKLIGHT="GPF6"
CONFIG_LCD_FLD0800R06A=y
CONFIG_IG_LCDRES_800x480=y
```
```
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
