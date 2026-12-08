# Desktop

- [Keyboard: console](#keyboard-console)
- [Keyboard: Xorg](#keyboard-xorg)
- [Black screen after the screensaver](#black-screen-after-the-screensaver)


## Keyboard: console

The compact keyboard has no ISO `<>|` key (keycode 86): `<` and `>` are
printed on the `Z` key. With the Spanish `es` keymap, keycode 44 (`Z`) only
gives `z / Z / « / <`, so `>` cannot be typed.

Build an `es-kira-n7000` keymap from the default Spanish one, with keycode 44
remapped:

| Keys | Output |
| :--- | :----- |
| `Z` | `z` |
| `Shift` + `Z` | `Z` |
| `AltGr` + `Z` | `<` |
| `AltGr` + `Shift` + `Z` | `>` |

```sh
# Start from a complete, include-free map, then append the overrides
zcat /path/to/base.kmap.gz > es-kira-n7000.map
printf '\naltgr keycode 44 = less\nshift altgr keycode 44 = greater\n' >> es-kira-n7000.map
gzip -c es-kira-n7000.map > es-kira-n7000.kmap.gz
sudo cp es-kira-n7000.kmap.gz /usr/share/kbd/keymaps/es-kira-n7000.kmap.gz
loadkeys es-kira-n7000
```

To load it at boot, in `/etc/rc.conf`:

```sh
KEYMAP=es-kira-n7000
```


## Keyboard: Xorg

X does not use the console keymap. It needs two fixes:

1. **evdev rules.** X starts with `rules: base`, which expects the old
   `xfree86` keycodes. The device sends **evdev** keycodes (AltGr=108, Up=111,
   Left=113, Right=114, Down=116), so AltGr behaves like Enter and the arrows
   are scrambled until the `evdev` rules are forced.
2. **`<` and `>` on `Z`.** Same as on the console: override `<AB01>` with a
   partial symbols file, `/usr/share/X11/xkb/symbols/es-kira-n7000`:

   ```
   partial alphanumeric_keys
   xkb_symbols "z_ltgt" {
       key <AB01> { [ z, Z, less, greater ] };
   };
   ```

   `partial` only overrides that key; the rest comes from `es`, merged with
   `+`. The keys give the same output as in the console table.

Apply both in `~/.xinitrc`, before the window manager:

```sh
setxkbmap -rules evdev -model pc105 -layout "es+es-kira-n7000(z_ltgt)"
```


## Black screen after the screensaver

When the screensaver starts, the screen goes black and a key press does not
bring it back. The system is alive (SSH works).

**Cause:** two layers blank the panel independently:

1. X, with DPMS and its screensaver.
2. The kernel console (`fbcon`), after `consoleblank` seconds:

   ```
   $ cat /sys/module/*/parameters/consoleblank
   900
   ```

On a key press during the blackout, the backlight driver reacts (the
`Error string, N` lines are a harmless debug print of the keypad driver):

```
[ 30.355000] Error string, N
[ 30.355000] Error string, N
[ 30.380000] imapbl intensity updated
```

So the backlight comes back, but X's DPMS state stays off and the screen stays
black. The vendor `imapfb` driver (fbdev, no KMS) does not reconcile both.

**Fix:** turn off console blanking, so only X controls the screen. Right now:

```sh
for tty in /dev/tty[1-9] /dev/tty1[0-9]; do
  TERM=linux setterm -blank 0 -powersave off -powerdown 0 < "$tty" > "$tty" 2>/dev/null
done
```

To keep it, run the same loop from `/etc/rc.local`, or add `consoleblank=0` to
the kernel command line passed by u-boot.

**If it still happens,** compare both states right after a blackout:

```sh
cat /sys/class/graphics/fb0/blank
xset q | grep -A4 DPMS
```

If the backlight comes back but the screen stays black, `imapfb` is not
resuming the panel after its own DPMS off. Turn off DPMS in X and use a locker
that does not power the panel down (`i3lock`, `xss-lock` + `xsecurelock`):

```sh
xset -dpms
xset s off
```
