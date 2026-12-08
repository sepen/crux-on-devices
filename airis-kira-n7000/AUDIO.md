# Audio (ES8328 codec)

- [Problem: the mixer has no controls](#problem-the-mixer-has-no-controls)
- [Option 1: hardware volume over I2C (recommended)](#option-1-hardware-volume-over-i2c-recommended)
- [Option 2: ALSA softvol](#option-2-alsa-softvol)


## Problem: the mixer has no controls

Playback works (mpv, SDL), but `alsamixer` shows nothing, so there is no way to
change the volume.

The card and the codec are detected:

```
$ cat /proc/asound/cards
 0 [imapx200       ]: es8328 - imapx200
                      imapx200 (es8328)

$ aplay -l
card 0: imapx200 [imapx200], device 0: ES8328 HiFi es8328-0 []

$ amixer -c 0 controls     # empty
$ amixer -c 0 scontrols    # empty
```

It is not udev (`/dev/snd/controlC0` exists with the right permissions) nor
I2C (the codec probes fine):

```
$ dmesg | grep -i es8328
es8328: Audio Codec Driver v0.12
asoc: es8328 <-> imapx200-i2s mapping ok
```

**Cause:** the vendor `es8328` driver (v0.12) sets up the playback DAI but
never registers the codec's ALSA controls (`snd_soc_add_controls`).


## Option 1: hardware volume over I2C (recommended)

Write the codec's DAC volume registers directly. It is real hardware volume:
no CPU cost and no softvol buffer underruns on the slow IMAPX200.

- The codec is on I2C bus 1, address `0x10` (`UU` in `i2cdetect`: claimed by
  the driver).
- Registers `0x1a` (LDACVOL) and `0x1b` (RDACVOL): `0x00` = 0 dB (max),
  `0xC0` = mute.
- Writes need `-f` because the driver holds the chip. It is safe: the driver
  never touches these registers.

Install `i2c-tools` (in the imapx200-arm overlay) and try it:

```sh
sudo prt-get depinst i2c-tools
sudo i2cset -f -y 1 0x10 0x1a 0x60    # left channel audibly lower
sudo i2cset -f -y 1 0x10 0x1a 0x00    # back to 0 dB
```

### i2cvol script

The `i2cvol` script wraps these writes, keeps the level in
`~/.cache/i2cvol.state` and prints `45%` or `muted`:

```sh
sudo install -m 0755 i2cvol.sh /usr/local/bin/i2cvol
i2cvol set 80
i2cvol up
i2cvol down
i2cvol mute
i2cvol status
```

### Permissions

`i2cset` only needs write access to `/dev/i2c-1`, so give it to an `i2c`
group instead of using sudo, and call `i2cset -f -y` without sudo in the
script:

```sh
sudo tee /etc/udev/rules.d/99-i2c.rules <<'EOF'
KERNEL=="i2c-[0-9]*", GROUP="i2c", MODE="0660"
EOF
sudo groupadd -f i2c
sudo usermod -aG i2c sepen
sudo udevadm control --reload && sudo udevadm trigger
```

Until then, a sudoers rule lets it run without a password prompt (check the
path with `which i2cset`):

```
# /etc/sudoers.d/i2cvol
sepen ALL=(ALL) NOPASSWD: /usr/sbin/i2cset
```

### polybar

Replace the `internal/alsa` module, which binds to a `Master` control that
does not exist, with a script module:

```ini
[module/alsa]
type = custom/script
exec = i2cvol status
interval = 2
format = <label>
format-prefix = " "
format-prefix-foreground = ${colors.primary}
label = %output%
label-foreground = ${colors.foreground}
click-left = i2cvol mute
scroll-up = i2cvol up
scroll-down = i2cvol down
```

Scroll over it to change the volume, left-click to toggle mute.


## Option 2: ALSA softvol

Without touching I2C, an ALSA `softvol` plugin adds a software `Master`
control. It scales every sample on the CPU, which is noticeable on this SoC.

`/etc/asound.conf`:

```
pcm.!default { type plug; slave.pcm "softvol" }
pcm.softvol {
    type softvol
    slave.pcm "hw:0,0"
    control { name "Master"; card 0 }
    min_dB -51.0
    max_dB 0.0
}
ctl.!default { type hw; card 0 }
```

A `~/.asoundrc` overrides it, so remove or empty it. The control appears the
first time something plays through `default`:

```sh
aplay -D default /usr/share/sounds/alsa/Noise.wav
alsamixer
```

Applications must play to `default`, not `hw:0,0` (in mpv:
`--audio-device=alsa/default`). The fader level is stored per user.
