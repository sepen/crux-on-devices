udev 175 was the last one used in CRUX before switching to eudev (udev fork by gentoo)

https://github.com/pavlinux/udev/blob/master/NEWS

IMPORTANT CHANGES:

udev 176
========
The 'devtmpfs' filesystem is required now, udev will not create or delete
device nodes anymore, it only adjusts permissions and ownership of device
nodes and maintains additional symlinks.

A writable /run directory (ususally tmpfs) is required now for a fully
functional udev, there is no longer a fallback to /dev/.udev.


Thant means we need DEVTMPFS in 2.6.32.9 kernel or use udev175

eudev also requires DEVTMPFS to work properly


For udev 3.2.1 to work (basic support) we need to create
```
$ ls -la /lib/udev/devices/
total 16
drwxr-xr-x 4 root root 4096 Jun 27 03:07 .
drwxr-xr-x 4 root root 4096 Jun 26 12:04 ..
crw------- 1 root root 5, 1 Jun 26 14:03 console
lrwxrwxrwx 1 root root   11 Jun 26 15:55 core -> /proc/kcore
lrwxrwxrwx 1 root root   13 Jun 26 15:54 fd -> /proc/self/fd
crw-rw-rw- 1 root root 1, 3 Jun 26 14:03 null
crw-rw-rw- 1 root tty  5, 2 Nov 12  2012 ptmx
drwxr-xr-x 2 root root 4096 Jun 26 11:58 pts
crw-rw-rw- 1 root root 1, 8 Nov 12  2012 random
drwxr-xr-x 2 root root 4096 Jun 26 11:58 shm
lrwxrwxrwx 1 root root   15 Jun 26 15:55 stderr -> /proc/self/fd/2
lrwxrwxrwx 1 root root   15 Jun 26 15:55 stdin -> /proc/self/fd/0
lrwxrwxrwx 1 root root   15 Jun 26 15:55 stdout -> /proc/self/fd/1
crw--w---- 1 root tty  4, 0 Jun 26 16:20 tty0
crw--w---- 1 root tty  4, 1 Jun 26 16:20 tty1
crw-rw-rw- 1 root root 1, 9 Nov 12  2012 urandom
crw-rw-rw- 1 root root 1, 5 Jun 26 14:03 zero
```

^^ that should be create by eudev's Pkgfile 


AL FINAL USANDO UDEV-175 FUNCIONA SIN PROBLEMAS
por si acaso dejo el Pkgfile de lo que consegui con udev
```
    ./configure --prefix=/usr \
                --sbindir=/sbin --bindir=/sbin \
                --sysconfdir=/etc \
                --with-rootprefix= \
                --with-rootlibdir=/lib \
                --libexecdir=/lib \
                --disable-introspection \
                --disable-manpages \
                --enable-split-usr

    make CFLAGS="$CFLAGS -D_GNU_SOURCE"
    make install DESTDIR=$PKG
    make -C man install DESTDIR=$PKG

    # create binary hwdb
    LD_LIBRARY_PATH=$PKG/lib \
    $PKG/sbin/udevadm hwdb --update --root=$PKG

    # Devices
    install -d $PKG/lib/{firmware,udev/devices/{pts,shm}}
    install -d $PKG/{lib,sbin,run}

    # Populate nodes
    mknod -m 600 $PKG/lib/udev/devices/console c 5 1
    mknod -m 666 $PKG/lib/udev/devices/null c 1 3
    mknod -m 666 $PKG/lib/udev/devices/zero c 1 5
    ln -s /proc/self/fd $PKG/lib/udev/devices/fd
    ln -s /proc/self/fd/0 $PKG/lib/udev/devices/stdin
    ln -s /proc/self/fd/1 $PKG/lib/udev/devices/stdout
    ln -s /proc/self/fd/2 $PKG/lib/udev/devices/stderr
    ln -s /proc/kcore $PKG/lib/udev/devices/core

    # Add CRUX items
    install -m 0755 $SRC/start_udev $PKG/sbin
    install -m 0644 $SRC/81-crux.rules $PKG/lib/udev/rules.d
```


NOTA: /etc/prt-get.aliases --- udev: eudev

