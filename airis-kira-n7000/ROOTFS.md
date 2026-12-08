# Building an ARMv6 CRUX rootfs

The 2.6.32.9 kernel limits glibc: from 2.24 on, glibc needs Linux 3.2, so
stock CRUX-ARM rootfs newer than 3.2 stop with `FATAL: kernel too old`. The
way forward is CRUX 3.8 ports on a legacy toolchain (glibc 2.22, gcc 7.5.0,
binutils 2.30), built for ARMv6 + VFP. Those ports live in the
[imapx200-arm](https://github.com/sepen/crux-ports-imapx200-arm) overlay.

The same rootfs also serves as a chroot on the [odroid-xu4](../odroid-xu4) to
build packages faster.

- [Bootstrap from a CRUX-ARM 3.2 chroot](#bootstrap-from-a-crux-arm-32-chroot)
- [Ports that conflict with glibc 2.22](#ports-that-conflict-with-glibc-222)
- [udev 175 instead of eudev](#udev-175-instead-of-eudev)
- [Go: build for ARMv6](#go-build-for-armv6)


## Bootstrap from a CRUX-ARM 3.2 chroot

Start from the CRUX-ARM 3.2 rootfs in a chroot, with the ports under
`/root/ports`.

1. Update `ca-certificates` first; without it `ports -u` cannot download
   anything.
2. The 3.2 `make` segfaults. Build a static `make` 3.82 outside the chroot,
   install it in the chroot, and use it to rebuild `make` 4.2.1:

   ```sh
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

3. Rebuild `pkgutils` and set the ARMv6 flags in `/etc/pkgmk.conf`
   (`-march=armv6 -mfloat-abi=hard -mfpu=vfp`).
4. Put the overlay first in `/etc/prt-get.conf` and rebuild everything with
   `prt-get sysup`, updating the ports that fail:

   ```
   prtdir /usr/ports/imapx200-arm
   prtdir /usr/ports/core-arm
   prtdir /usr/ports/core
   ...
   ```

Problems found on the way:

- `man-pages` fails to install because `time.1.gz` belongs to the `time`
  port: install it with `pkgadd -f`.
- `git` needs a newer `expat` (2.8.1).
- `cpk` fails to build with gcc 5, so it is built outside the chroot.
- `fakeroot` 1.21 is no longer on `ftp.debian.org` (404).

<details>
<summary>Ports installed and updated by the first sysup</summary>

Installed: ncurses openssl zlib flex libgmp diffutils ed libpcre findutils
gdbm glibc gzip hdparm iptables kbd kmod xz m4 pkg-config sysklogd tar tzdata
procps bindutils wget file sudo binutils libmpfr libcap curl openssh exim grep
iproute2 perl man-db bash gawk gettext libarchive rsync sed shadow vim

Updated: coreutils iputils dhcpcd util-linux libusb pciutils gcc e2fsprogs
libdevmapper

</details>


## Ports that conflict with glibc 2.22

glibc 2.22 still ships these files, so `libnsl` and `libxcrypt` must not be
installed:

| Port | Files also in glibc 2.22 |
| :--- | :----------------------- |
| libnsl | `usr/include/rpcsvc/yp*.{h,x}`, `usr/include/rpcsvc/ypclnt.h`, `usr/lib/libnsl.{a,so}` |
| libxcrypt | `usr/include/crypt.h`, `usr/lib/libcrypt.{a,so}` |


## udev 175 instead of eudev

From udev 176 on, devtmpfs is required: udev no longer creates device nodes,
it only sets permissions and symlinks, and it needs a writable `/run`. eudev
has the same requirement. The 2.6.32.9 kernel has no devtmpfs, so the rootfs
uses **udev 175**, the last one CRUX shipped before eudev
([udev NEWS](https://github.com/pavlinux/udev/blob/master/NEWS)).

The [udev](https://github.com/sepen/crux-ports-imapx200-arm/tree/main/udev)
port in the overlay builds it with the static nodes udev 175 copies into
`/dev` at boot (`/lib/udev/devices`: `console`, `null`, `zero`, the
`/proc/self/fd` links, `pts` and `shm`), plus the CRUX `start_udev` and
`81-crux.rules`. So that ports depending on `eudev` take `udev`, add to
`/etc/prt-get.aliases`:

```
udev: eudev
```

The [/dev comparison](HARDWARE.md#dev-kirbian-vs-crux) shows the nodes Kirbian
creates.


## Go: build for ARMv6

Go defaults to `GOARM=7`, which assumes VFPv3. The ARM1136 (VFP11) core only
has VFPv2, so a `GOARM=7` binary dies with `SIGILL` at start, with no warning at
build time. Set it in `/etc/pkgmk.conf` so every Go port gets it:

```sh
# Go defaults to GOARM=7 (assumes VFPv3), but this board's ARM1136/VFP11
# core only has VFPv2 -- a GOARM=7 binary crashes with SIGILL at runtime.
export GOOS=linux
export GOARCH=arm
export GOARM=6
```
