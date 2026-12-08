- [  9358.651] (EE) AIGLX error: dlopen of /usr/lib/dri/i965_dri.so failed (/usr/lib/dri/i965_dri.so: cannot open shared object file: No such file or directory)
[  9358.651] (EE) AIGLX error: unable to load driver i965
[  9358.651] (EE) AIGLX error: dlopen of /usr/lib/dri/swrast_dri.so failed (/usr/lib/dri/swrast_dri.so: cannot open shared object file: No such file or directory)
[  9358.651] (EE) AIGLX error: unable to load driver swrast
[  9358.651] (EE) GLX: could not load software renderer


--- se necesita contrib/libva-intel-driver

) pkginfo -o i965
Package             File
libva-intel-driver  usr/lib/dri/i965_drv_video.so
sepen@zenbook-x86_64 ~/devel/crux-on-devices/asus-zenbook < main?
) grep i965 /var/log/Xorg.0.log
[  9653.397] (II) intel(0): [DRI2]   DRI driver: i965
[  9653.397] (EE) AIGLX error: dlopen of /usr/lib/dri/i965_dri.so failed (/usr/lib/dri/i965_dri.so: cannot open shared object file: No such file or directory)
[  9653.397] (EE) AIGLX error: unable to load driver i965


--- y luego todavia hace falta rebuild de opt/mesa para que haga el fichero i965_dri.so
