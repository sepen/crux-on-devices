# Xorg Screensaver Black Screen Issue (imapfb / iMAPx200)

## Symptom

When the screensaver kicks in, the display goes black and does not wake up
on keyboard input. The system is not frozen — SSH access still works fine.

## Root Cause

Two independent blanking layers are fighting over the same panel:

1. **X (DPMS/screensaver)** blanks the display after its own timeout.
2. **Kernel console blanking (`fbcon`)** also blanks the framebuffer
   independently, confirmed via:

   ```
   cat /sys/module/*/parameters/consoleblank
   900
   ```

Since X grabs the input devices, key presses never reach the console layer
the "normal" way, yet `dmesg` shows the kernel backlight driver (`imapbl`)
still reacting to key presses:

```
[ 30.355000] Error string, N
[ 30.355000] Error string, N
[ 30.380000] imapbl intensity updated
```

This pattern (two debug lines immediately followed by a backlight update)
repeats on every key press during blackout, proving the kernel/backlight
layer *does* see the input and re-enables the backlight — but X's own DPMS
state stays out of sync with it, so the rendered screen stays black even
though the backlight is lit. The `imapfb` driver is a vendor/fbdev-style DDX
(no modern KMS), so it does not reconcile the two states.

`Error string, N` itself appears to be a harmless debug print from the
keypad/backlight driver, unrelated to the actual failure.

## Fix

Disable kernel-level console blanking so only X controls screen power.

**Test immediately (no reboot):**

```bash
for tty in /dev/tty[1-9] /dev/tty1[0-9]; do
  TERM=linux setterm -blank 0 -powersave off -powerdown 0 < "$tty" > "$tty" 2>/dev/null
done
```

**Make it permanent (GRUB):**

1. Edit `/etc/default/grub`, add to `GRUB_CMDLINE_LINUX`:
   ```
   consoleblank=0
   ```
2. Run `update-grub` (or the distro equivalent).
3. Reboot.

## If the problem persists

Compare framebuffer blank state vs. X DPMS state right after a blackout:

```bash
cat /sys/class/graphics/fb0/blank
xset q | grep -A4 DPMS
```

If the backlight still comes back on a key press but the screen stays black,
the issue is the `imapfb` DDX failing to properly resume the panel after its
own DPMS-off. Workaround: disable X's own DPMS entirely and rely on a
software-only screen lock (no power-off):

```bash
xset -dpms
xset s off
```

Then use a visual-only locker (e.g. `i3lock`, `xss-lock` + `xsecurelock`)
instead of letting DPMS power down the panel.
