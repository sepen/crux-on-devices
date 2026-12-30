# Xorg

This is for the 6.12 kernel. For 3.2, see [Kernel.md](Kernel.md#linux-32).


## Install

Install Xorg with the `mesa` port from the [overlay](README.md#ports), which has the driver for the GPU and doesn't need `llvm`:

```shell
$ sudo prt-get depinst xorg xorg-xf86-input-evdev xterm
```

Copy [10-efikamx.conf](etc/X11/xorg.conf.d/10-efikamx.conf):

```shell
$ sudo install -D -m 644 etc/X11/xorg.conf.d/10-efikamx.conf /etc/X11/xorg.conf.d/10-efikamx.conf
```

It uses the `modesetting` driver without acceleration, and `evdev` for the keyboard and the mouse. The keyboard layout is Spanish. For another one, change `XkbLayout`.

Create `~/.xinitrc` with the program to start and run `startx`:

```shell
#!/bin/sh
exec openbox-session
```

`dbus-core: error connecting to system bus` in `/var/log/Xorg.0.log` is harmless when `dbus` is not running.


## Resolution

The display unit runs at 133 MHz, which is the limit for the pixel clock. 1920x1080 at 60 Hz needs 148.5 MHz, so Full HD monitors start in a lower mode.

[10-efikamx.conf](etc/X11/xorg.conf.d/10-efikamx.conf) starts in 1440x900 with less blanking than usual. Remove the `Monitor` section to let Xorg choose the mode.

1920x1080 works at 50 Hz, if the monitor accepts it:

```shell
$ xrandr --newmode 1920x1080R50 116 1920 1968 2000 2080 1080 1083 1088 1106 +hsync -vsync
$ xrandr --addmode HDMI-1 1920x1080R50
$ xrandr --output HDMI-1 --mode 1920x1080R50
```


## GPU

The Z430 works with the `msm` driver of the kernel and `freedreno` of Mesa. The firmware, the `yamato` files, comes from the `linux-firmware` port. The driver is not loaded at boot:

```shell
$ sudo modprobe msm
$ ls /dev/dri
```

`renderD128` is the GPU. `/etc/modprobe.d/msm.conf`, from the `linux-efikamx` port, sets the option that this GPU needs.

The desktop is **slower** with the GPU, so it is off in `10-efikamx.conf`. To try it, remove `AccelMethod` and `ShadowFB` from that file and restart Xorg. 3D programs are not tested.


## Known issues

- **The screen goes black for a moment, now and then:** seen with an HDMI to VGA adapter. It doesn't happen with a monitor connected over HDMI.
- **Windows move slowly when there are several:** Xorg copies the pixels with the CPU. A lower resolution helps.
