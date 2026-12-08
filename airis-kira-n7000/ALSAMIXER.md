## Audio: ALSA mixer has no controls (IMAPX200 / ES8328)

### Symptom

On the Airis Kira N7000 (IMAPX200 SoC, kernel 2.6.32), audio plays fine
through `mpv` or SDL, but `alsamixer` shows no controls — you cannot adjust
volume from the mixer.

### Diagnosis

The card and codec are detected correctly:

```
$ cat /proc/asound/cards
 0 [imapx200       ]: es8328 - imapx200
                      imapx200 (es8328)

$ aplay -l
card 0: imapx200 [imapx200], device 0: ES8328 HiFi es8328-0 []
```

But the mixer exposes nothing:

```
$ amixer -c 0 controls     # empty
$ amixer -c 0 scontrols    # empty
```

The control device node exists and has correct permissions (so it is **not**
a udev problem):

```
$ ls -l /dev/snd/
crw-rw---T 1 root audio 116,  0 ... controlC0
crw-rw---T 1 root audio 116, 16 ... pcmC0D0p
...
```

And the codec probes cleanly over I2C (so it is **not** an I2C/probe failure):

```
$ dmesg | grep -i es8328
es8328: Audio Codec Driver v0.12
asoc: es8328 <-> imapx200-i2s mapping ok
```

**Root cause:** the vendor's `es8328` driver (v0.12) sets up the playback DAI
but never registers the codec's ALSA controls (`snd_soc_add_controls`). So
playback works, but there is no mixer to configure. This is a driver
limitation, not a configuration or udev issue.

### Fix (software volume via ALSA softvol)

Rather than patch and recompile the kernel driver, add an ALSA `softvol`
plugin that provides a software "Master" control visible in `alsamixer`.

Create `/etc/asound.conf` (system-wide, all users) with:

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

> If any user has a `~/.asoundrc`, remove or empty it — the per-user file
> takes precedence and would override `/etc/asound.conf`.

Create the control by playing something through the `default` device once:

```
aplay -D default /usr/share/sounds/alsa/Noise.wav
```

Then open the mixer — the "Master" fader is now available:

```
alsamixer
```

### Notes

- Applications must use the `default` device (not `hw:0,0` directly) to go
  through softvol. In mpv, force it if needed: `--audio-device=alsa/default`.
- The config file is shared, but ALSA stores the fader state per user; each
  user's control is created the first time they play through `default`.
