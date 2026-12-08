## Volume without ALSA softvol (hardware volume via I2C)

### Why

The vendor ES8328 driver (v0.12, kernel 2.6.32) sets up playback but never
registers any ALSA mixer controls, so `alsamixer`/`amixer` are empty. The usual
workaround is an ALSA `softvol` plugin, but softvol attenuates every sample on
the CPU — noticeable on the weak IMAPX200 and a source of buffer underruns.

Instead, we write the codec's DAC volume registers directly over I2C. This is
real hardware volume: zero CPU cost, no softvol, no kernel recompile.

The codec sits on I2C bus 1 at address `0x10` (shown as `UU` in `i2cdetect`,
i.e. claimed by the driver). Volume registers: `0x1a` = LDACVOL, `0x1b` =
RDACVOL, where `0x00` = 0 dB (max) and `0xC0` = mute. Writes use `-f` (force)
because the driver holds the chip; this is safe, as the driver never touches
these registers.

### 1. Install i2c-tools

```
# adjust to your package manager
sudo apt-get install i2c-tools     # or opkg install i2c-tools, etc.
```

Quick check (register 0x1a = left DAC; a high value attenuates):

```
sudo i2cset -f -y 1 0x10 0x1a 0x60    # audibly lowers volume
sudo i2cset -f -y 1 0x10 0x1a 0x00    # back to 0 dB
```

### 2. Install the i2cvol script

Copy `i2cvol.sh` to your PATH and make it executable:

```
sudo cp i2cvol.sh /usr/local/bin/i2cvol
sudo chmod +x /usr/local/bin/i2cvol
```

The script keeps volume state in `~/.cache/i2cvol.state` and prints a plain
value (`45%` or `muted`) so it is safe to call from the shell:

```
i2cvol set 80
i2cvol up
i2cvol down
i2cvol mute
i2cvol status
```

### 3. sudo / permissions

The script currently calls `sudo i2cset`. To allow polybar (running as your
user) to change volume without a password prompt, add a sudoers rule
(check the path with `which i2cset`):

```
sudo visudo -f /etc/sudoers.d/i2cvol
# then add:
sepen ALL=(ALL) NOPASSWD: /usr/sbin/i2cset
```

> **TODO:** drop sudo entirely. `i2cset` only needs write access to
> `/dev/i2c-1`, which is a file-permission matter, not root. Add a udev rule
> and put the user in an `i2c` group, then change `I2CSET` in the script from
> `sudo i2cset -f -y` to `i2cset -f -y`:
>
> ```
> sudo tee /etc/udev/rules.d/99-i2c.rules <<'EOF'
> KERNEL=="i2c-[0-9]*", GROUP="i2c", MODE="0660"
> EOF
> sudo groupadd -f i2c
> sudo usermod -aG i2c sepen
> sudo udevadm control --reload && sudo udevadm trigger
> ```

### 4. polybar

Replace the old `internal/alsa` block (which bound to a non-existent `Master`
mixer) with a `custom/script` module driving `i2cvol`. A static speaker icon is
used as a prefix, so the script's output stays plain text:

```ini
; =========================
; Audio (ES8328 via I2C)
; =========================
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

Scroll over the module to change volume, left-click to toggle mute.
