### Keyboard remap (console / tty)

The Airis Kira N7000 ships with a compact keyboard where some keys are
grouped together to save space. In particular, the `<` and `>` symbols are
silk-screened onto the `Z` key instead of having the dedicated ISO `<>|`
key (kernel keycode 86) found on full-size layouts.

Because that physical key is missing, the standard Spanish (`es`) keymap
leaves `>` unreachable: on keycode 44 (the `Z` key) it only maps
`z / Z / « / <`, while `>` lives on the absent keycode 86. So we remap
keycode 44 on top of the default keymap to expose both symbols:

| Combination        | Output |
|--------------------|--------|
| `Z`                | `z`    |
| `Shift` + `Z`      | `Z`    |
| `AltGr` + `Z`      | `<`    |
| `AltGr` + `Shift` + `Z` | `>` |

We generate a self-contained console keymap, `es-kira-n7000.kmap.gz`, by
taking the default Spanish map and appending the overrides:

```sh
# Start from a complete, include-free map, then append the overrides
zcat /path/to/base.kmap.gz > es-kira-n7000.map
printf '\naltgr keycode 44 = less\nshift altgr keycode 44 = greater\n' >> es-kira-n7000.map
gzip -c es-kira-n7000.map > es-kira-n7000.kmap.gz
sudo cp es-kira-n7000.kmap.gz /usr/share/kbd/keymaps/es-kira-n7000.kmap.gz
```

Load it (and test `z Z < >`):

```sh
loadkeys es-kira-n7000
```

To make it permanent, set it in `/etc/rc.conf`:

```sh
KEYMAP=es-kira-n7000
```

### Keyboard remap (Xorg / X11)

X does not use the console keymap; it has its own layer (XKB). Two fixes are
needed on the Airis Kira N7000.

**1. Wrong XKB rules.** By default X came up with `rules: base`, which assumes
the legacy `xfree86` keycode set. This device delivers modern **evdev**
keycodes (AltGr=108, Up=111, Left=113, Right=114, Down=116 — all correct),
so under the `base` rules every keycode is translated to the wrong keysym:
AltGr behaved like Enter and the arrow keys were scrambled. The fix is to
force the `evdev` rules.

**2. Grouped `<`/`>` key.** As on the console, the compact keyboard has no
dedicated ISO `<>|` key: the standard `es` layout only maps `z / Z / « / <`
onto the `Z` key (`<AB01>`), leaving `>` unreachable. We override that single
key with a partial XKB symbols file and merge it on top of `es`.

Create `/usr/share/X11/xkb/symbols/es-kira-n7000`:

```
partial alphanumeric_keys
xkb_symbols "z_ltgt" {
    key <AB01> { [ z, Z, less, greater ] };
};
```

`partial` means it only overrides the `Z` key, so no `include` is required —
the base `es` layout supplies everything else and this snippet is merged with
the `+` notation.

This gives:

| Combination        | Output |
|--------------------|--------|
| `Z`                | `z`    |
| `Shift` + `Z`      | `Z`    |
| `AltGr` + `Z`      | `<`    |
| `AltGr` + `Shift` + `Z` | `>` |

Apply both fixes from `~/.xinitrc` (before launching the window manager):

```sh
setxkbmap -rules evdev -model pc105 -layout "es+es-kira-n7000(z_ltgt)"
```
