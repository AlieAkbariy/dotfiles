# Arch i3 dotfiles

An X11 desktop managed with chezmoi. i3 handles tiling, i3bar keeps workspaces
and system metrics visible at the top, and Picom, Rofi, Dunst, and Alacritty share a
graphite palette with a muted teal accent. The session includes Fish, Dolphin,
NetworkManager, Bluetooth, clipboard history, screenshots, and lock-on-idle
and suspend.

## Install on Arch

From a local TTY, run the commands as your desktop user. The installer uses
sudo for package operations and runs a full Arch upgrade when packages are
missing.

```bash
sudo pacman -Syu --needed chezmoi git
chezmoi init --apply git@github.com:AlieAkbariy/dotfiles.git
startx
```

See [fresh Arch setup](docs/FRESH_ARCH.md) for network and developer tooling
setup and [migration](docs/MIGRATION.md) for switching an existing desktop.

## Controls

| Shortcut | Action |
| --- | --- |
| Super+Enter | Terminal |
| Super+D / Super+Space / right-click the top bar | Applications |
| Super+grave | Find an open window |
| Super+E | Files |
| Super+Q | Close window |
| Super+arrows | Focus; add Shift to move, Ctrl to resize |
| Super+R | Resize mode, Escape to return |
| Super+H / Super+B | Horizontal / vertical split |
| Super+F / Super+Shift+F | Fullscreen / floating |
| Super+1–0 | Switch workspace; add Shift to move and follow, Ctrl to move only |
| Super+Tab / Super+Shift+Tab | Show / send window to scratchpad |
| Super+V / Super+T | Clipboard history / choose wallpaper |
| Print / Shift+Print / Ctrl+Print | Select and annotate / save full screen / select and copy |
| Alt+Shift | Toggle US and Persian layouts |
| Super+L | Lock |
| Super+Shift+E | Session menu |
| Super+Shift+C / Super+Shift+R | Reload / restart i3 |

The session uses Xorg's detected display modes. An executable
`~/.config/i3/local-session` can set per-host display placement, refresh
rates, or input properties before the wallpaper and desktop services start.

## Maintain

Run `chezmoi update` for updates and `./tools/validate.sh` to validate the
templates and package list. Keep credentials and machine-specific shell
aliases in private, unmanaged files.
