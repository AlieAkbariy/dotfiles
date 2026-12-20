# Arch i3 dotfiles

An X11 desktop managed with chezmoi. i3 handles tiling, i3bar keeps workspaces
and system metrics visible at the top, and Picom, Rofi, Dunst, and Alacritty share a
graphite palette with a muted teal accent. The session includes Fish, Yazi,
NetworkManager, Bluetooth, clipboard history, screenshots, and lock-on-idle
and suspend. JetBrains Mono is the UI font, with Papirus app icons
and Nerd Font glyphs on the top bar.

Workspace buttons use icons. The status area displays network, volume, CPU
usage and temperature, memory usage, free disk space, Docker status, battery,
and the local date and time.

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
| Super+E | Yazi file manager |
| Super+Q | Close window |
| Super+arrows | Focus; add Shift to move, Ctrl to resize |
| Super+R | Resize mode, Escape to return |
| Super+H / Super+B | Horizontal / vertical split |
| Super+F / Super+Shift+F | Fullscreen / floating |
| Super+1–0 | Switch workspace; add Shift to move and follow, Ctrl to move only |
| Super+Tab / Super+Shift+Tab | Show / send window to scratchpad |
| Super+V / Super+T | Clipboard history / choose wallpaper |
| Print | Save the full screen to the Pictures/Screenshots folder |
| Super+Print | Copy the full screen to the clipboard |
| Ctrl+X | Select and save a region |
| Super+Ctrl+X | Select and copy a region |
| Alt+Shift | Toggle US and Persian layouts |
| Super+L | Lock |
| Super+Shift+E | Session menu |
| Super+Shift+C / Super+Shift+R | Reload / restart i3 |

Ctrl+X is a global i3 binding, so apps no longer receive it as Cut.

The session uses Xorg's detected display modes. An executable
`~/.config/i3/local-session` can set per-host display placement, refresh
rates, or input properties before the wallpaper and desktop services start.

Workspaces **1, 3, 7, and 8** are for code. New windows for matching apps are
routed to **2 Browser**, **4 Postman**, **5 Telegram**, **6 Files**,
**9 Database**, and **10 VPN**.

## Browser fonts

Firefox and Chrome use JetBrains Mono as their default web font and Vazirmatn
NL for Arabic-script text. Fontconfig also uses Vazirmatn NL as the system
fallback for Persian. Firefox also applies the fonts to text on sites that
specify their own fonts. For the same override in Chrome, load the unpacked
extension from `~/.local/share/browser-fonts` on the Extensions page.

## Fish and SSH

Alacritty starts Fish. Run `ssha` to unlock `~/.ssh/id_ed25519` in the
shared OpenSSH agent for this login. New terminals reuse the agent. Run
`sshd` to unload the key, or pass a key path to either command.

## Local development services

`dev-up mysql` starts MySQL and the local Docker Engine when needed. Other
service names are `postgres`, `rabbitmq`, `redis`, and `rustfs`. Run
`dev-up` to start all five, `dev-down` to stop them, `dev-ps` for status,
or `dev-logs SERVICE` to follow logs. All ports bind to localhost.

Local defaults are `dev` / `dev` for MySQL, PostgreSQL, and RabbitMQ,
`root` / `root` for MySQL administration, password `dev` for Redis, and
`DEV` / `dev12345` for RustFS. A local `~/Docker/.env` can override them.
If the stack was initialized with the old generated credentials, run
`dev-docker simple-credentials` once to change the existing logins.
Named volumes keep service data after stopping. Automatic restart is disabled.

## Docker on demand

Run `docker-up` to start the local Docker Engine and your existing Compose
projects and standalone containers. Run `docker-down` to stop the containers,
daemon, and activation socket and disable Docker at boot. The commands are
managed by chezmoi in `~/.local/bin`. Applying the dotfiles also disables
Docker service and socket startup when they were enabled.

Run `docker-prune-images` to remove dangling images. Add `--all` to review
and remove every image unused by an existing container.

## Maintain

Run `chezmoi update` for updates and `./tools/validate.sh` to validate the
templates and package list. Keep credentials and machine-specific shell
aliases in private, unmanaged files.
