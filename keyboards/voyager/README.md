# Voyager

The files in `keymap/` are the source of truth for this keyboard. Edit them
here, review the diff, then build and flash from the dotfiles root:

```sh
make voyager-build
make voyager-flash
```

Nix must be installed with flakes enabled (the dotfiles bootstrap configures
this). The first build downloads the toolchain and firmware source. Subsequent
builds reuse Nix's cache. The firmware is available at
`build/voyager/voyager.bin`; build output is ignored by Git and chezmoi.

`voyager-flash` first builds the current source, then runs the pinned Zapp CLI
against that exact file. Connect the Voyager by USB and press its physical reset
button when prompted. The existing system layer also has Reset at the `-` key:
hold the Space thumb key and tap `-` to enter the bootloader. Flashing is never
part of `chezmoi apply`.

## Editing the layout

- `keymap/keymap.c`: the three layers, modifier keys, and RGB actions.
- `keymap/config.h`: timing, lighting, and the original Oryx serial identifier.
- `keymap/rules.mk`: enabled firmware features.
- `keymap/keymap.json`: ZSA modules, including the Navigator trackpad.

The layers are Main (0), Sym+Num (1), and Brd+Sys (2). F and the left thumb Tab
use normal QMK tap/hold modifiers:

| Key            | Tap | Hold         |
| -------------- | --- | ------------ |
| F              | F   | Left Option  |
| Left thumb Tab | Tab | Left Control |

There are no double-tap shortcuts. Double-tapping F types `ff`; double-tapping
Tab sends two Tabs.

Use the same shortcuts as on the regular keyboard:

- AeroSpace: hold F (Option), tap the Space thumb key, release both, then press
  the command key (`g` for the guide, `h/j/k/l` to focus windows).
- tmux: hold the left thumb Tab (Control), tap Space, release both, then press
  the command key (`g` for the tmux guide).
- macOS search: hold the dedicated bottom-left Command key and tap Space.

For thumb Control, keep Tab held while pressing and releasing Space. Completing
that tap selects Control immediately, without waiting for the hold timeout.
Tapping and releasing Tab alone still sends Tab. Other dual-purpose modifiers,
including F/Option, retain their original timing: wait for the hold action
before tapping Space. The dedicated Right Control key also works for Control +
Space. AeroSpace and tmux actions stay in their respective dotfiles, so changing
those actions normally requires no firmware rebuild.

## Reproducible builds

`flake.nix` pins ZSA's firmware25 source to a commit and content hash, including
its Git submodules. `flake.lock` pins Nixpkgs, which supplies QMK, the ARM
compiler, and Zapp. Builds run in Nix's build environment and omit QMK's
variable build timestamp. No global QMK setup or firmware checkout is needed.

To update the tools intentionally:

```sh
nix flake update --flake path:./keyboards/voyager
make voyager-build
```

To update ZSA firmware, change `src.rev` and `version` in `flake.nix`,
temporarily set `src.hash` to `pkgs.lib.fakeHash`, and build. Replace it with
the actual hash reported by Nix, then build again. Review and commit the source
pin or lockfile changes together with any required layout adaptations.

## Origin and recovery

The baseline is the layout originally installed on the Voyager:
[Oryx revision 404PY4](https://configure.zsa.io/voyager/layouts/4WbZ3/404PY4/0).
Its four exported source files are preserved unchanged in `original/` for
comparison and recovery. Edit `keymap/`, not `original/`.

The active layout preserves all three original layers and every key position:
QWERTY, number row, punctuation, home-row modifiers, thumb keys, Caps Word,
symbols/numpad, function keys, navigation, media, RGB controls, and Navigator.

The intentional differences from the original are:

- F uses ordinary tap-F / hold-Option instead of a tap dance. Its obsolete
  double-tap Option+F action is removed; use Option+Space then F for fullscreen.
- Tap-dance support is disabled. Tab keeps its tap-Tab / hold-Control
  assignment, with permissive hold enabled only for this thumb key to make
  chords easier. No double-tap prefix gestures are added.
- The serial metadata still refers to the intermediate Oryx revision `bvjwvD`;
  it is not a unique identifier for locally built firmware.

Command+Space, Option+Space, and Control+Space use the same host shortcuts as
the regular Mac keyboard. No additional modifier layer or key relocation has
been introduced. The original Oryx revision remains available as a recovery
firmware download.

Local edits do not update Oryx. The retained serial identifier points Keymapp at
the intermediate Oryx layout, so its visual layout can become outdated after
local changes. Use the source here when checking current assignments.

Upstream projects: [ZSA QMK](https://github.com/zsa/qmk_firmware) and
[Zapp](https://github.com/zsa/zapp).
