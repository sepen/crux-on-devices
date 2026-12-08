Creo un chroot con crux-arm 3.2

La idea es compilar un sistema base actualizado para ARMv6 VFP

Meto todo en un dir /root/ports

El primer puerto necesario es ca-certificates, lo pongo up-to-date, sin esto no puedo hacer ports -u

He tenido que hacer make-3.82 fuera del chroot porque el que habia daba segfault

```
name=make
version=3.82
release=1
source=(ftp://ftp.gnu.org/gnu/$name/$name-$version.tar.bz2)

build() {
    cd $name-$version

    export CFLAGS="-O2 -pipe -march=armv6 -mfloat-abi=hard -mfpu=vfp -fcommon"
    export LDFLAGS="-static"

    sed -i 's/__alloca/alloca/g' glob/glob.c
    sed -i 's/__stat/stat/g' glob/glob.c

    ./configure --prefix=/usr --disable-nls
    make
    make DESTDIR=$PKG install
    rm -r $PKG/usr/share/info
}
```

Este make (3.82) lo instalo en la crux-arm 3.2 chroot, como es static funciona y me permite recompilar make (4.2.1) para ya no tener segfault

```
# make -v
GNU Make 4.2.1
Built for arm-unknown-linux-gnueabihf
Copyright (C) 1988-2016 Free Software Foundation, Inc.
License GPLv3+: GNU GPL version 3 or later <http://gnu.org/licenses/gpl.html>
This is free software: you are free to change and redistribute it.
There is NO WARRANTY, to the extent permitted by law.
```

Luego rehago pkgutils y asi reinstalarlo y dejar un pkgmk.conf con los CFLAGS de ARMv6

Partiendo de que tengo:
```
prtdir /usr/ports/kira-n7000
prtdir /usr/ports/core-arm
prtdir /usr/ports/core
...
```

Rehago con prt-get sysup a ver donde falla y si tengo que ir actualizando ports
Esto me dara un sistema base con el que hacer un rootfs armv6 para el kira n7000
y por otro lado un rootfs para hacerle chroot en el odroid y poder generar cpk packages
```
-- Packages installed
ncurses
openssl
zlib
flex
libgmp
diffutils
ed
libpcre
findutils
gdbm
glibc
gzip
hdparm
iptables
kbd
kmod
xz
m4
pkg-config
sysklogd
tar
tzdata
procps
bindutils
wget
file
sudo
binutils
libmpfr
libcap
curl
openssh
exim
grep
iproute2
perl
man-db
bash
gawk
gettext
libarchive
rsync
sed
shadow
vim
-- Packages updated
coreutils
iputils
dhcpcd
util-linux
libusb
pciutils
gcc
e2fsprogs
libdevmapper
gcc
```

Failed packages
- man-pages: peta en time.1.gz al instalar porque este file es del port time, lo fuerzo con pkgadd -f para solucionarlo


Renombrado crux-ports-arm-kira-n7000 crux-ports-arm-imapx200

Ahora la idea es meter git y cada nuevo port o upgrade directamente subirlo al repo, luego subir los paquetes cpk
asi en el kira-n7000 solo tengo que instalar con cpk y puedo usar el chroot en el odroid para compilar paquetes

Instalar git
- expat obsoleto, se actualiza a 2.8.1

El resto instala ok, asi que creo unusuario `sepen` y su home para usar git
Toco sudoers para darle permisos a %wheel
Creo el .ssh/id_rsa y el .git/config
Clono el repo en home/sepen/devel

Ahora quiero hacer `cpk` pero falla con gcc-5.x.x asi que lo hago desde fuera del chroot

Quiero actualizar todos los ports que hay en el repo por si alguno falla
- fakeroot
curl: (22) The requested URL returned error: 404 Not Found
=======> ERROR: Downloading 'http://ftp.debian.org/debian/pool/main/f/fakeroot/fakeroot_1.21.orig.tar.gz' failed.








## En el arranque no tenemos DEVTMPFS ni nada de Esto

En kirbian durante el arranque pone:
Waiting for /dev to be fully populated
