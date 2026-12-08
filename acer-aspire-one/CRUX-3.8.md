

Do not install `xorg-xf86-video-intel`, use `modesetting` instead

> modesetting uses the kernel's DRM/KMS interface directly, which means it talks straight to the GPU without legacy acceleration layers. This makes it simpler, more stable, and better supported by modern Mesa.
> The traditional xf86-video-intel driver (DDX) is legacy and mainly maintained for old Xorg setups. It relies on UXA/SNA for 2D acceleration, which can be complex and sometimes conflict with newer Mesa/Gallium3D.
> In contrast, modesetting works with any GPU supported by the kernel DRM driver, avoids legacy code paths, and is easier to maintain — especially on minimal or source-based distributions like CRUX.
> It may not always give higher raw performance on very old hardware, but it provides a clean, predictable, and future-proof setup

Create `/etc/X11/xorg.conf.d/20-modesetting.conf`

```
Section "Device"
    Identifier "Intel Graphics"
    Driver "modesetting"
    Option "AccelMethod" "glamor"
EndSection
```

```shell
$ glxinfo | grep "Extended renderer info" -A 14
Extended renderer info (GLX_MESA_query_renderer):
    Vendor: Mesa Project (0x8086)
    Device: i915 (chipset: 945GME) (0x27ae)
    Version: 25.2.6
    Accelerated: yes
    Video memory: 192MB
    Unified memory: yes
    Preferred profile: compat (0x2)
    Max core profile version: 0.0
    Max compat profile version: 2.1
    Max GLES1 profile version: 1.1
    Max GLES[23] profile version: 2.0
OpenGL vendor string: Mesa Project
OpenGL renderer string: i915 (chipset: 945GME)
OpenGL version string: 2.1 Mesa 25.2.6-1
```

Touchpad

/etc/X11/xorg.conf.d/40-libinput.conf

```
Section "InputClass"
	Identifier "libinput touchpad catchall"
	MatchIsTouchpad "on"
	MatchDevicePath "/dev/input/event*"
	Driver "libinput"
	Option "Tapping" "on"
EndSection
```
